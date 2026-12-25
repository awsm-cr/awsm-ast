# The official testsuites, for the shards that check a part of awsm with them. awsm-core
# has its own, since it changes some scripts before it runs them.
require "json"
require "./driver"

module Testsuite
  extend self

  # A repository with scripts, and the commit that is tested.
  record Source, repository : String, commit : String, place : String

  CORE       = Source.new("WebAssembly/spec", "7296ef2a49f97948933a429d754ef3beb4a132ac", "test/core")
  THREADS    = Source.new("WebAssembly/threads", "cc535ada1aa21cfaa3cabf3ac73b89acef78a0a0", "test/core/threads")
  COMPONENTS = Source.new("WebAssembly/component-model", "5a1a972d35f3583bc818577cf787ecf21f8bc0a2", "test")

  # A script, and the commands that wasm-tools found in it. They are in *json*, next to
  # the modules or components that they use.
  record Script, name : String, path : String, json : String do
    def commands : Array(JSON::Any)
      JSON.parse(File.read(json))["commands"].as_a
    end

    # The name for a file or directory.
    def file_name : String
      name.gsub('/', "__")
    end

    # The modules that commands use, with the type of the command. Paths end in `.wat` if
    # the script quotes the module, and in `.wasm` otherwise.
    def modules : Array({String, String})
      commands.compact_map do |command|
        command["filename"]?.try { |file| {command["type"].as_s, File.join(File.dirname(json), file.as_s)} }
      end
    end
  end

  # All scripts of *source* by name. Fetches and converts them, unless that was done
  # before in the directory *work*.
  def scripts(work : String, tools : String, jobs : Int32, source : Source = CORE) : Array(Script)
    root = File.join(Driver.checkout(work, source.repository, source.commit), source.place)
    paths = Dir.glob(File.join(root, "**", "*.wast")).sort!
    Driver.fail("there are no scripts in #{root}") if paths.empty?
    # Another commit has other scripts.
    directory = File.join(work, "converted", source.commit)
    Driver.map(paths, jobs) do |path|
      name = path.lchop(root).lchop('/').rchop(".wast")
      script = Script.new(name, path, File.join(directory, name.gsub('/', "__"), "commands.json"))
      convert(script, tools)
      script
    end
  end

  private def convert(script : Script, tools : String) : Nil
    return if File.exists?(script.json)
    directory = File.dirname(script.json)
    Dir.mkdir_p(directory)
    Driver.run!(tools, ["json-from-wast", script.path, "-o", "#{script.json}.tmp", "--wasm-dir", directory])
    File.rename("#{script.json}.tmp", script.json)
  end

  # Has *checker* answer *requests*, one per line. It prints a line for each problem, and
  # after each request `DONE`, the request, and what it has to say about it, separated by
  # tabs. Returns the problems, and what was said about each request.
  def ask(checker : String, requests : Array(String), timeout : Time::Span = 5.minutes) : {Array(String), Array(String)}
    outcome = Driver.run(checker, input: requests.join { |request| "#{request}\n" }, timeout: timeout)
    done, problems = outcome.output.lines.partition(&.starts_with?("DONE\t"))
    answers = [] of String
    requests.zip?(done) do |request, line|
      break unless line && (line == "DONE\t#{request}" || line.starts_with?("DONE\t#{request}\t"))
      answers << line.lchop("DONE\t#{request}").lchop('\t')
    end
    unless outcome.success? && answers.size == requests.size && done.size == requests.size
      error = outcome.error.strip
      problems << "The checker did #{answers.size} of #{requests.size} requests, and ended with #{outcome.ending}: #{error[-500..]? || error}"
    end
    {problems, answers}
  end

  # Runs the program that checks a shard: parses its arguments, and yields the checker,
  # wasm-tools, a directory that no other process uses, and how many processes may run at
  # a time. The block returns what went wrong and a summary.
  def main(name : String, checker : String, directory : String,
           & : String, String, String, Int32 -> {Array(String), String}) : Nil
    work, jobs = File.join(directory, ".work"), System.cpu_count.to_i
    parser = OptionParser.new do |options|
      options.banner = "Usage: #{name} CHECKER [options], where CHECKER is built from conformance/#{checker}"
      options.on("--work DIRECTORY", "where scripts and modules go") { |path| work = path }
      options.on("-j N", "processes at a time") { |number| jobs = number.to_i }
    end
    parser.parse
    program = File.expand_path(ARGV[0]? || Driver.fail(parser.to_s))
    tools = Driver.tool("WASM_TOOLS", "wasm-tools")
    Driver.locked(work) do |place|
      problems, summary = yield program, tools, place, jobs
      Driver.report(problems.map(&.gsub("#{place}/", "")), 50)
      puts "#{summary}, #{problems.size} failures"
      exit 1 unless problems.empty?
    end
  end
end
