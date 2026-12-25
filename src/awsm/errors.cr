# Exception hierarchy for WebAssembly parsing, validation, execution, and host
# interop errors raised by Awsm.
#
# ```
# begin
#   raise Awsm::Error::InvalidMagic.new
# rescue ex : Awsm::Error::ParseError
#   puts ex.message
# end
# ```
module Awsm::Error
  # Base exception class for all Awsm errors.
  #
  # Rescue `Awsm::Error::Base` to catch any parsing, validation, runtime, or
  # host/import error raised by the library.
  #
  # ```
  # begin
  #   raise Awsm::Error::Base.new("something went wrong")
  # rescue ex : Awsm::Error::Base
  #   puts ex.message
  # end
  # ```
  class Base < Exception
  end

  # ====================
  # Parsing Errors
  # ====================

  # Base exception class for WebAssembly binary and text parsing errors.
  #
  # ```
  # begin
  #   raise Awsm::Error::ParseError.new("unexpected byte")
  # rescue ex : Awsm::Error::ParseError
  #   puts ex.message
  # end
  # ```
  class ParseError < Base
  end

  # Raised when a WebAssembly binary does not begin with the expected magic
  # number (`0x00 0x61 0x73 0x6D`, i.e., `\0asm`).
  #
  # ```
  # err = Awsm::Error::InvalidMagic.new
  # err.message # => "Invalid WASM magic number (expected 0x00 0x61 0x73 0x6D)"
  # ```
  class InvalidMagic < ParseError
    # Creates a new `InvalidMagic` error with the standard diagnostic message.
    def initialize
      super("Invalid WASM magic number (expected 0x00 0x61 0x73 0x6D)")
    end
  end

  # Raised when a WebAssembly binary header specifies an unsupported version
  # number.
  #
  # ```
  # err = Awsm::Error::InvalidVersion.new(2_u32)
  # err.message # => "Invalid WASM version: 2 (expected 1)"
  # ```
  class InvalidVersion < ParseError
    # Creates a new `InvalidVersion` error for the encountered *version*.
    #
    # - *version*: The unsupported WebAssembly binary version number read from the header.
    def initialize(version : UInt32)
      super("Invalid WASM version: #{version} (expected 1)")
    end
  end

  # Raised when the input stream ends prematurely while decoding a WebAssembly
  # binary or section.
  #
  # ```
  # err = Awsm::Error::UnexpectedEnd.new("code section")
  # err.message # => "Unexpected end of code section"
  # ```
  class UnexpectedEnd < ParseError
    # Creates a new `UnexpectedEnd` error describing where EOF occurred.
    #
    # - *context*: Description of the structure or stream being parsed (defaults to `"input"`).
    def initialize(context : String = "input")
      super("Unexpected end of #{context}")
    end
  end

  # Raised when a WebAssembly binary section fails structural decoding.
  #
  # ```
  # err = Awsm::Error::MalformedSection.new("type", "invalid func type marker")
  # err.message # => "Malformed type section: invalid func type marker"
  # ```
  class MalformedSection < ParseError
    # Creates a new `MalformedSection` error.
    #
    # - *section_name*: Name of the malformed section (for example, `"type"` or `"code"`).
    # - *reason*: Explanation of why the section is malformed.
    def initialize(section_name : String, reason : String)
      super("Malformed #{section_name} section: #{reason}")
    end
  end

  # Raised when a WebAssembly binary contains an unrecognized section ID byte.
  #
  # ```
  # err = Awsm::Error::UnknownSection.new(99_u8)
  # err.message # => "Unknown section ID: 99"
  # ```
  class UnknownSection < ParseError
    # Creates a new `UnknownSection` error for the given *section_id*.
    #
    # - *section_id*: Unrecognized section identifier byte.
    def initialize(section_id : UInt8)
      super("Unknown section ID: #{section_id}")
    end
  end

  # Raised when the decoder encounters an unrecognized WebAssembly instruction
  # opcode.
  #
  # ```
  # err = Awsm::Error::UnknownOpcode.new(0xFF_u8)
  # err.message # => "Unknown instruction opcode: 0xff"
  # ```
  class UnknownOpcode < ParseError
    # Creates a new `UnknownOpcode` error for the given *opcode*.
    #
    # - *opcode*: The unrecognized 8-bit or 16-bit instruction opcode.
    def initialize(opcode : UInt8 | UInt16)
      super("Unknown instruction opcode: 0x#{opcode.to_s(16)}")
    end
  end

  # ====================
  # Validation Errors
  # ====================

  # Base exception class for WebAssembly module validation errors.
  #
  # ```
  # begin
  #   raise Awsm::Error::ValidationError.new("invalid module")
  # rescue ex : Awsm::Error::ValidationError
  #   puts ex.message
  # end
  # ```
  class ValidationError < Base
  end

  # Raised when a value or operand type does not match the expected type during
  # validation or runtime type checking.
  #
  # ```
  # err = Awsm::Error::TypeMismatch.new("i32", "i64")
  # err.message # => "Type mismatch: expected i32, got i64"
  # ```
  class TypeMismatch < ValidationError
    # Creates a new `TypeMismatch` error.
    #
    # - *expected*: Human-readable name of the expected type.
    # - *got*: Human-readable name of the actual type encountered.
    def initialize(expected : String, got : String)
      super("Type mismatch: expected #{expected}, got #{got}")
    end
  end

  # Raised when referencing a type definition index that does not exist in the
  # module's type section.
  #
  # ```
  # err = Awsm::Error::UnknownType.new(5_u32)
  # err.message # => "Unknown type at index 5"
  # ```
  class UnknownType < ValidationError
    # Creates a new `UnknownType` error for the missing *type_idx*.
    #
    # - *type_idx*: The out-of-range type section index.
    def initialize(type_idx : UInt32)
      super("Unknown type at index #{type_idx}")
    end
  end

  # Raised when an index into a WebAssembly index space is out of bounds.
  #
  # ```
  # err = Awsm::Error::InvalidIndex.new("data", 4_u32)
  # err.message # => "Invalid data index: 4"
  # ```
  class InvalidIndex < ValidationError
    # Creates a new `InvalidIndex` error.
    #
    # - *kind*: Name of the index space (for example, `"data"` or `"elem"`).
    # - *index*: The invalid index value.
    def initialize(kind : String, index : UInt32)
      super("Invalid #{kind} index: #{index}")
    end
  end

  # Raised when a type index is out of bounds for the module's type space.
  #
  # ```
  # err = Awsm::Error::InvalidTypeIndex.new(3_u32)
  # err.message # => "Invalid type index: 3"
  # ```
  class InvalidTypeIndex < ValidationError
    # Creates a new `InvalidTypeIndex` error for the given *index*.
    #
    # - *index*: The out-of-bounds type index.
    def initialize(index : UInt32)
      super("Invalid type index: #{index}")
    end
  end

  # Raised when a function index is out of bounds for the module's function
  # space.
  #
  # ```
  # err = Awsm::Error::InvalidFunctionIndex.new(7_u32)
  # err.message # => "Invalid function index: 7"
  # ```
  class InvalidFunctionIndex < ValidationError
    # Creates a new `InvalidFunctionIndex` error for the given *index*.
    #
    # - *index*: The out-of-bounds function index.
    def initialize(index : UInt32)
      super("Invalid function index: #{index}")
    end
  end

  # Raised when a table index is out of bounds for the module's table space.
  #
  # ```
  # err = Awsm::Error::InvalidTableIndex.new(2_u32)
  # err.message # => "Invalid table index: 2"
  # ```
  class InvalidTableIndex < ValidationError
    # Creates a new `InvalidTableIndex` error for the given *index*.
    #
    # - *index*: The out-of-bounds table index.
    def initialize(index : UInt32)
      super("Invalid table index: #{index}")
    end
  end

  # Raised when a memory index is out of bounds for the module's memory space.
  #
  # ```
  # err = Awsm::Error::InvalidMemoryIndex.new(1_u32)
  # err.message # => "Invalid memory index: 1"
  # ```
  class InvalidMemoryIndex < ValidationError
    # Creates a new `InvalidMemoryIndex` error for the given *index*.
    #
    # - *index*: The out-of-bounds memory index.
    def initialize(index : UInt32)
      super("Invalid memory index: #{index}")
    end
  end

  # Raised when a global index is out of bounds for the module's global space.
  #
  # ```
  # err = Awsm::Error::InvalidGlobalIndex.new(4_u32)
  # err.message # => "Invalid global index: 4"
  # ```
  class InvalidGlobalIndex < ValidationError
    # Creates a new `InvalidGlobalIndex` error for the given *index*.
    #
    # - *index*: The out-of-bounds global index.
    def initialize(index : UInt32)
      super("Invalid global index: #{index}")
    end
  end

  # Raised when a local variable index is out of bounds for the current
  # function.
  #
  # ```
  # err = Awsm::Error::InvalidLocalIndex.new(10_u32)
  # err.message # => "Invalid local index: 10"
  # ```
  class InvalidLocalIndex < ValidationError
    # Creates a new `InvalidLocalIndex` error for the given *index*.
    #
    # - *index*: The out-of-bounds local variable index.
    def initialize(index : UInt32)
      super("Invalid local index: #{index}")
    end
  end

  # Raised when a branch instruction targets a label depth beyond the enclosing
  # control blocks.
  #
  # ```
  # err = Awsm::Error::InvalidLabelDepth.new(3_u32)
  # err.message # => "Invalid label depth: 3"
  # ```
  class InvalidLabelDepth < ValidationError
    # Creates a new `InvalidLabelDepth` error for the given *depth*.
    #
    # - *depth*: The invalid relative label depth.
    def initialize(depth : UInt32)
      super("Invalid label depth: #{depth}")
    end
  end

  # Raised when a module exports two or more definitions with the same export
  # name.
  #
  # ```
  # err = Awsm::Error::DuplicateExport.new("main")
  # err.message # => "Duplicate export name: main"
  # ```
  class DuplicateExport < ValidationError
    # Creates a new `DuplicateExport` error for the duplicated export *name*.
    #
    # - *name*: Export name that appeared more than once.
    def initialize(name : String)
      super("Duplicate export name: #{name}")
    end
  end

  # ====================
  # Runtime Errors (Traps)
  # ====================

  # Raised when loading or compiling takes more work than a `WorkLimit` allows.
  class WorkLimitExceeded < Base
    # The limit.
    getter maximum : UInt64

    def initialize(@maximum : UInt64)
      super("loading or compiling takes more than #{maximum} units of work")
    end
  end

  # Raised by loading or compiling after `WorkLimit#interrupt`.
  class WorkInterrupted < Base
    def initialize
      super("loading or compiling was interrupted")
    end
  end

  # Base exception class for errors occurring during WebAssembly execution.
  #
  # ```
  # begin
  #   raise Awsm::Error::RuntimeError.new("execution failed")
  # rescue ex : Awsm::Error::RuntimeError
  #   puts ex.message
  # end
  # ```
  class RuntimeError < Base
  end

  # Base exception class for WebAssembly traps (unrecoverable runtime errors
  # that immediately abort execution).
  #
  # ```
  # begin
  #   raise Awsm::Error::DivisionByZero.new
  # rescue ex : Awsm::Error::Trap
  #   puts "Trapped: #{ex.message}"
  # end
  # ```
  class Trap < RuntimeError
  end

  # ====================
  # Host/Import Errors
  # ====================

  # Raised when a module import cannot be resolved or does not match the
  # expected type provided by the host environment.
  #
  # ```
  # err = Awsm::Error::ImportError.new("env", "log", "missing function")
  # err.message # => "Failed to resolve import env.log: missing function"
  # ```
  class ImportError < Base
    # Creates a new `ImportError`.
    #
    # - *module_name*: Namespace/module name of the import.
    # - *import_name*: Field name of the import.
    # - *reason*: Explanation of why import resolution failed.
    def initialize(module_name : String, import_name : String, reason : String)
      super("Failed to resolve import #{module_name}.#{import_name}: #{reason}")
    end
  end

  # Raised when looking up an export name that does not exist on a module
  # instance.
  #
  # ```
  # err = Awsm::Error::ExportNotFound.new("add")
  # err.message # => "Export not found: add"
  # ```
  class ExportNotFound < Base
    # Creates a new `ExportNotFound` error for the missing export *name*.
    #
    # - *name*: Name of the export that could not be found.
    def initialize(name : String)
      super("Export not found: #{name}")
    end
  end

  # Raised when attempting to invoke an export that is not a function (for
  # example, a memory, table, or global export).
  #
  # ```
  # err = Awsm::Error::NotAFunction.new("memory")
  # err.message # => "Export 'memory' is not a function"
  # ```
  class NotAFunction < Base
    # Creates a new `NotAFunction` error for the given export *name*.
    #
    # - *name*: Name of the non-function export.
    def initialize(name : String)
      super("Export '#{name}' is not a function")
    end
  end

  # Raised when calling a WebAssembly function with a different number of
  # arguments than its signature declares.
  #
  # ```
  # err = Awsm::Error::WrongNumberOfArguments.new(2, 1)
  # err.message # => "Wrong number of arguments: expected 2, got 1"
  # ```
  class WrongNumberOfArguments < Base
    # Creates a new `WrongNumberOfArguments` error.
    #
    # - *expected*: Number of arguments required by the function signature.
    # - *got*: Number of arguments actually supplied by the caller.
    def initialize(expected : Int32, got : Int32)
      super("Wrong number of arguments: expected #{expected}, got #{got}")
    end
  end
end
