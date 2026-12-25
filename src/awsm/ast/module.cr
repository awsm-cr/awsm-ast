module Awsm::AST
  # An import: where it comes from and the type it must have.
  struct Import
    # An imported function, given by its type section index.
    record FunctionImport, type_idx : UInt32
    # An imported table.
    record TableImport, table_type : Types::TableType
    # An imported memory.
    record MemoryImport, mem_type : Types::MemType
    # An imported global.
    record GlobalImport, global_type : Types::GlobalType
    # An imported exception tag.
    record TagImport, tag_type : Types::TagType

    # What is imported.
    alias Descriptor = FunctionImport | TableImport | MemoryImport | GlobalImport | TagImport

    # Name of the module to import from.
    getter module_name : String
    # Name of the export within that module.
    getter name : String
    # Kind and required type of the imported entity.
    getter descriptor : Descriptor

    # Creates an import.
    def initialize(@module_name : String, @name : String, @descriptor : Descriptor)
    end

    # The kind of entity imported.
    def kind : Types::ExternalKind
      case @descriptor
      in FunctionImport then Types::ExternalKind::Function
      in TableImport    then Types::ExternalKind::Table
      in MemoryImport   then Types::ExternalKind::Memory
      in GlobalImport   then Types::ExternalKind::Global
      in TagImport      then Types::ExternalKind::Tag
      end
    end
  end

  # An export.
  struct Export
    # Name the entity is exported under.
    getter name : String
    # Kind of entity.
    getter kind : Types::ExternalKind
    # Index of the entity, imports included.
    getter index : UInt32

    # Creates an export.
    def initialize(@name : String, @kind : Types::ExternalKind, @index : UInt32)
    end
  end

  # A function defined by the module.
  struct Function
    # Type section index of the signature.
    getter type_idx : UInt32
    # Types of the local variables that follow the parameters.
    getter locals : Array(Types::ValueType)
    # The instructions.
    getter body : Expression

    # Creates a function.
    def initialize(@type_idx : UInt32, @locals : Array(Types::ValueType), @body : Expression)
    end
  end

  # A table defined by the module.
  struct Table
    # The table's type.
    getter table_type : Types::TableType
    # Constant expression for the initial elements, or `nil` for null.
    getter init : Expression?

    # Creates a table.
    def initialize(@table_type : Types::TableType, @init : Expression? = nil)
    end
  end

  # A global defined by the module.
  struct Global
    # The global's type.
    getter global_type : Types::GlobalType
    # Constant expression for the initial value.
    getter init : Expression

    # Creates a global.
    def initialize(@global_type : Types::GlobalType, @init : Expression)
    end
  end

  # An element segment: references to copy into tables.
  struct Element
    # When a segment is copied.
    enum Mode
      # During instantiation.
      Active
      # On demand, by `table.init` and the array instructions.
      Passive
      # Never; the segment only makes functions available to `ref.func`.
      Declarative
    end

    # When the segment is copied.
    getter mode : Mode
    # Destination table of an active segment.
    getter table_idx : UInt32?
    # Constant expression for the destination index of an active segment.
    getter offset : Expression?
    # Reference type of the elements.
    getter elem_type : Types::ValueType
    # One constant expression per element.
    getter init : Array(Expression)
    # Whether several threads may use the segment at the same time, as in the
    # shared-everything-threads proposal.
    getter? shared : Bool

    # Creates a segment. `.active`, `.passive` and `.declarative` are simpler.
    def initialize(@mode : Mode, @table_idx : UInt32?, @offset : Expression?,
                   @elem_type : Types::ValueType, @init : Array(Expression), @shared : Bool = false)
    end

    # Creates a segment that is copied during instantiation.
    def self.active(table_idx : UInt32, offset : Expression, elem_type : Types::ValueType, init : Array(Expression), shared : Bool = false)
      new(Mode::Active, table_idx, offset, elem_type, init, shared)
    end

    # Creates a segment that is copied on demand.
    def self.passive(elem_type : Types::ValueType, init : Array(Expression), shared : Bool = false)
      new(Mode::Passive, nil, nil, elem_type, init, shared)
    end

    # Creates a segment that only declares references.
    def self.declarative(elem_type : Types::ValueType, init : Array(Expression), shared : Bool = false)
      new(Mode::Declarative, nil, nil, elem_type, init, shared)
    end
  end

  # A data segment: bytes to copy into a memory.
  struct Data
    # When a segment is copied.
    enum Mode
      # During instantiation.
      Active
      # On demand, by `memory.init` and the array instructions.
      Passive
    end

    # When the segment is copied.
    getter mode : Mode
    # Destination memory of an active segment.
    getter mem_idx : UInt32?
    # Constant expression for the destination address of an active segment.
    getter offset : Expression?
    # The bytes.
    getter init : Bytes
    # Whether several threads may use the segment at the same time, as in the
    # shared-everything-threads proposal.
    getter? shared : Bool

    # Creates a segment. `.active` and `.passive` are simpler.
    def initialize(@mode : Mode, @mem_idx : UInt32?, @offset : Expression?, @init : Bytes, @shared : Bool = false)
    end

    # Creates a segment that is copied during instantiation.
    def self.active(mem_idx : UInt32, offset : Expression, init : Bytes, shared : Bool = false)
      new(Mode::Active, mem_idx, offset, init, shared)
    end

    # Creates a segment that is copied on demand.
    def self.passive(init : Bytes, shared : Bool = false)
      new(Mode::Passive, nil, nil, init, shared)
    end
  end

  # Binary sections that carry module contents, in the order they must appear.
  # `SectionKind#id` is the byte that identifies one.
  enum SectionKind : UInt8
    Type
    Import
    Function
    Table
    Memory
    Tag
    Global
    Export
    Start
    Element
    DataCount
    Code
    Data

    # Binary identifier of the section.
    def id : UInt8
      case self
      in Type      then 1_u8
      in Import    then 2_u8
      in Function  then 3_u8
      in Table     then 4_u8
      in Memory    then 5_u8
      in Tag       then 13_u8
      in Global    then 6_u8
      in Export    then 7_u8
      in Start     then 8_u8
      in Element   then 9_u8
      in DataCount then 12_u8
      in Code      then 10_u8
      in Data      then 11_u8
      end
    end

    # The section with binary identifier *id*, or `nil`.
    def self.from_id?(id : UInt8) : SectionKind?
      each { |kind| return kind if kind.id == id }
      nil
    end
  end

  # A custom section: named bytes that do not affect execution.
  struct CustomSection
    # Section name.
    getter name : String
    # Section contents after the name.
    getter data : Bytes
    # The section this one directly follows, or `nil` if it comes before all
    # others.
    getter after : SectionKind?

    # Creates a custom section, by default at the end of the module.
    def initialize(@name : String, @data : Bytes, @after : SectionKind? = SectionKind::Data)
    end
  end

  # A core WebAssembly module.
  #
  # ```
  # i32 = Awsm::Types::ValueType::I32
  # mod = Awsm::AST::Module.new
  # mod.types << Awsm::Types::FuncType.new([] of Awsm::Types::ValueType, [i32])
  # body = [Awsm::AST::I32ConstInstruction.new(42)] of Awsm::AST::Instruction
  # mod.functions << Awsm::AST::Function.new(0_u32, [] of Awsm::Types::ValueType, body)
  # mod.exports << Awsm::AST::Export.new("answer", Awsm::Types::ExternalKind::Function, 0_u32)
  # ```
  class Module
    # Deepest nesting of blocks the parsers accept. Everything that walks a
    # function body recursively can rely on this bound.
    MAX_BLOCK_DEPTH = 4096

    # File the module was read from, for diagnostics.
    property filename : String?
    # Type definitions.
    getter types = Types::TypeSection.new
    # Imports. They come first in each index space.
    getter imports = [] of Import
    # Functions defined by the module.
    getter functions = [] of Function
    # Tables defined by the module.
    getter tables = [] of Table
    # Memories defined by the module.
    getter memories = [] of Types::MemType
    # Exception tags defined by the module.
    getter tags = [] of Types::TagType
    # Globals defined by the module.
    getter globals = [] of Global
    # Exports.
    getter exports = [] of Export
    # Index of the function to run after instantiation.
    property start : UInt32?
    # Element segments.
    getter elements = [] of Element
    # Data segments.
    getter data = [] of Data
    # Custom sections in order of appearance.
    getter custom_sections = [] of CustomSection

    # Creates an empty module.
    def initialize(@filename : String? = nil)
    end

    {% for kind in %w(function table memory global tag) %}
      # Number of {{kind.id}} imports, which is the index of the first
      # {{kind.id}} the module defines itself.
      def import_{{(kind == "function" ? "func" : kind).id}}_count : UInt32
        @imports.count(&.kind.{{kind.id}}?).to_u32
      end
    {% end %}

    # Number of functions, imports included.
    def function_count : UInt32
      import_func_count + @functions.size.to_u32
    end
  end
end
