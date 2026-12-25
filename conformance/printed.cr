# Compares modules by what `wasm-tools print` writes for them, so that nothing awsm
# leaves out or changes goes unnoticed.
require "./driver"

module Printed
  extend self

  # What is wrong with *ours*, a binary module that should be the same as *original*.
  def difference(tools : String, original : String, ours : String) : String?
    texts = {original, ours}.map do |path|
      outcome = Driver.run(tools, ["print", path])
      return "wasm-tools cannot print #{path}: #{outcome.ending} #{outcome.error.strip[0, 200]}" unless outcome.success?
      normalize(outcome.output)
    end
    "prints differently" unless texts[0] == texts[1]
  end

  # Rewrites spellings that mean the same to the shortest one, which awsm's encoder has.
  def normalize(text : String) : String
    # An `else` with nothing in it.
    text = text.gsub(/(?m)^ *else *\n( *end)/, "\\1")
    # A recursion group of one type.
    text = text.gsub(/(?m)^( *)\(rec\n *(\(type .*\))\n *\)$/, "\\1\\2")
    # Table 0 of an active element segment.
    name = text.match(/\(table (\$\S+) \(;0;\)/).try { |match| "|#{Regex.escape(match[1])}" }
    text = text.gsub(/(?m)^( *\(elem [^()]*\(;\d+;\) )\(table (?:0#{name})\) /, "\\1")
    # Elements of type `(ref func)` given as expressions.
    text.gsub(/(?m)\(ref func\)((?: \(ref\.func [^()]+\))+)\)$/) { "func#{$1.gsub(/\(ref\.func ([^()]+)\)/, "\\1")})" }
  end
end
