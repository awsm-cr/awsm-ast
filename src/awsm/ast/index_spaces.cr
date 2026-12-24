module Awsm::AST
  # The types of everything a module can refer to by index, imports first.
  #
  # Building this once is cheaper than searching the imports on every lookup.
  # It is a snapshot: later changes to the module are not reflected.
  class IndexSpaces
    # Type section index of every function.
    getter functions = [] of UInt32
    # Type of every table.
    getter tables = [] of Types::TableType
    # Type of every memory.
    getter memories = [] of Types::MemType
    # Type of every global.
    getter globals = [] of Types::GlobalType
    # Type of every exception tag.
    getter tags = [] of Types::TagType

    # Collects the index spaces of *mod*.
    def initialize(mod : Module)
      mod.imports.each do |import|
        case descriptor = import.descriptor
        in Import::FunctionImport then @functions << descriptor.type_idx
        in Import::TableImport    then @tables << descriptor.table_type
        in Import::MemoryImport   then @memories << descriptor.mem_type
        in Import::GlobalImport   then @globals << descriptor.global_type
        in Import::TagImport      then @tags << descriptor.tag_type
        end
      end
      mod.functions.each { |function| @functions << function.type_idx }
      mod.tables.each { |table| @tables << table.table_type }
      @memories.concat(mod.memories)
      mod.globals.each { |global| @globals << global.global_type }
      @tags.concat(mod.tags)
    end
  end
end
