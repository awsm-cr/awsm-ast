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

  # Raised when a WebAssembly instruction has invalid immediates or encoding.
  #
  # ```
  # err = Awsm::Error::MalformedInstruction.new("invalid memory alignment")
  # err.message # => "Malformed instruction: invalid memory alignment"
  # ```
  class MalformedInstruction < ParseError
    # Creates a new `MalformedInstruction` error.
    #
    # - *reason*: Description of what is malformed about the instruction.
    def initialize(reason : String)
      super("Malformed instruction: #{reason}")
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

  # Raised when structured control flow validation fails (for example,
  # mismatched block/end nesting or invalid branch arity).
  #
  # ```
  # err = Awsm::Error::ControlFlowError.new("unexpected else instruction")
  # err.message # => "unexpected else instruction"
  # ```
  class ControlFlowError < ValidationError
  end

  # Raised when a module declares more than one linear memory under WebAssembly
  # 1.0 rules.
  #
  # ```
  # err = Awsm::Error::MultipleMemories.new
  # err.message # => "Multiple memories not allowed in WASM 1.0"
  # ```
  class MultipleMemories < ValidationError
    # Creates a new `MultipleMemories` error with the standard diagnostic message.
    def initialize
      super("Multiple memories not allowed in WASM 1.0")
    end
  end

  # Raised when a module declares more than one table under WebAssembly 1.0
  # rules.
  #
  # ```
  # err = Awsm::Error::MultipleTables.new
  # err.message # => "Multiple tables not allowed in WASM 1.0"
  # ```
  class MultipleTables < ValidationError
    # Creates a new `MultipleTables` error with the standard diagnostic message.
    def initialize
      super("Multiple tables not allowed in WASM 1.0")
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

  # Raised when the operand or call stack exceeds its maximum capacity.
  #
  # ```
  # err = Awsm::Error::StackOverflow.new
  # err.message # => "Stack overflow"
  # ```
  class StackOverflow < Trap
    # Creates a new `StackOverflow` trap with the standard diagnostic message.
    def initialize
      super("Stack overflow")
    end
  end

  # Raised when an instruction attempts to pop a value from an empty operand
  # stack.
  #
  # ```
  # err = Awsm::Error::StackUnderflow.new
  # err.message # => "Stack underflow"
  # ```
  class StackUnderflow < Trap
    # Creates a new `StackUnderflow` trap with the standard diagnostic message.
    def initialize
      super("Stack underflow")
    end
  end

  # Raised when control flow attempts to pop a frame from an empty control
  # stack.
  #
  # ```
  # err = Awsm::Error::ControlStackUnderflow.new
  # err.message # => "Control stack underflow"
  # ```
  class ControlStackUnderflow < Trap
    # Creates a new `ControlStackUnderflow` trap with the standard diagnostic message.
    def initialize
      super("Control stack underflow")
    end
  end

  # Raised when a linear memory load or store accesses bytes outside the
  # allocated memory bounds.
  #
  # ```
  # err = Awsm::Error::MemoryAccessOutOfBounds.new(65536_u32, 4_u32, 65536_u32)
  # err.message # => "Memory access out of bounds: offset=65536, size=4, memory_size=65536"
  # ```
  class MemoryAccessOutOfBounds < Trap
    # Creates a new `MemoryAccessOutOfBounds` trap.
    #
    # - *offset*: Starting byte offset of the attempted memory access.
    # - *size*: Number of bytes requested by the access.
    # - *memory_size*: Current total size of the linear memory in bytes.
    def initialize(offset : UInt32, size : UInt32, memory_size : UInt32)
      super("Memory access out of bounds: offset=#{offset}, size=#{size}, memory_size=#{memory_size}")
    end
  end

  # Raised when an integer division or remainder instruction has a divisor of
  # zero.
  #
  # ```
  # err = Awsm::Error::DivisionByZero.new
  # err.message # => "Division by zero"
  # ```
  class DivisionByZero < Trap
    # Creates a new `DivisionByZero` trap with the standard diagnostic message.
    def initialize
      super("Division by zero")
    end
  end

  # Raised when a signed integer arithmetic or truncation operation overflows
  # the representable range (such as `INT_MIN / -1`).
  #
  # ```
  # err = Awsm::Error::IntegerOverflow.new("i32.div_s")
  # err.message # => "Integer overflow in i32.div_s"
  # ```
  class IntegerOverflow < Trap
    # Creates a new `IntegerOverflow` trap for the given *operation*.
    #
    # - *operation*: Name of the instruction or operation that overflowed.
    def initialize(operation : String)
      super("Integer overflow in #{operation}")
    end
  end

  # Raised when a numeric conversion instruction receives an unconvertible
  # value (such as converting `NaN` to an integer).
  #
  # ```
  # err = Awsm::Error::InvalidConversion.new("f64", "i32")
  # err.message # => "Invalid conversion from f64 to i32"
  # ```
  class InvalidConversion < Trap
    # Creates a new `InvalidConversion` trap.
    #
    # - *from*: Source value type name.
    # - *to*: Target value type name.
    def initialize(from : String, to : String)
      super("Invalid conversion from #{from} to #{to}")
    end
  end

  # Raised when `call_indirect` resolves a function whose signature does not
  # match the expected function type.
  #
  # ```
  # err = Awsm::Error::IndirectCallTypeMismatch.new
  # err.message # => "Indirect call type mismatch"
  # ```
  class IndirectCallTypeMismatch < Trap
    # Creates a new `IndirectCallTypeMismatch` trap with the standard diagnostic message.
    def initialize
      super("Indirect call type mismatch")
    end
  end

  # Raised when an indirect call or table lookup references an index outside
  # the defined table elements.
  #
  # ```
  # err = Awsm::Error::UndefinedElement.new(8_u32)
  # err.message # => "Undefined element at index 8"
  # ```
  class UndefinedElement < Trap
    # Creates a new `UndefinedElement` trap for the given table *index*.
    #
    # - *index*: Table element index that was not defined.
    def initialize(index : UInt32)
      super("Undefined element at index #{index}")
    end
  end

  # Raised when `call_indirect` targets a table slot that holds a null
  # (uninitialized) function reference.
  #
  # ```
  # err = Awsm::Error::UninitializedElement.new(2_u32)
  # err.message # => "Uninitialized element at index 2"
  # ```
  class UninitializedElement < Trap
    # Creates a new `UninitializedElement` trap for the given table *index*.
    #
    # - *index*: Table element index containing an uninitialized entry.
    def initialize(index : UInt32)
      super("Uninitialized element at index #{index}")
    end
  end

  # Raised when execution reaches a WebAssembly `unreachable` instruction.
  #
  # ```
  # err = Awsm::Error::Unreachable.new
  # err.message # => "Unreachable instruction executed"
  # ```
  class Unreachable < Trap
    # Creates a new `Unreachable` trap with the standard diagnostic message.
    def initialize
      super("Unreachable instruction executed")
    end
  end

  # Raised when metered execution exceeds its configured instruction (gas)
  # budget.
  #
  # ```
  # err = Awsm::Error::GasExhausted.new(100_000_u64)
  # err.message # => "Gas exhausted: execution limit of 100000 instructions reached"
  # ```
  class GasExhausted < Trap
    # Creates a new `GasExhausted` trap for the exceeded instruction *limit*.
    #
    # - *limit*: Maximum number of instructions permitted before trapping.
    def initialize(limit : UInt64)
      super("Gas exhausted: execution limit of #{limit} instructions reached")
    end
  end

  # Raised when nested function calls exceed the configured maximum call stack
  # depth.
  #
  # ```
  # err = Awsm::Error::CallStackLimitExceeded.new(1024_u32)
  # err.message # => "Call stack depth limit exceeded: 1024"
  # ```
  class CallStackLimitExceeded < Trap
    # Creates a new `CallStackLimitExceeded` trap for the exceeded *limit*.
    #
    # - *limit*: Maximum allowed call stack depth.
    def initialize(limit : UInt32)
      super("Call stack depth limit exceeded: #{limit}")
    end
  end

  # Raised when a memory allocation or growth request exceeds the configured
  # page limit.
  #
  # ```
  # err = Awsm::Error::MemoryLimitExceeded.new(512_u32, 256_u32)
  # err.message # => "Memory limit exceeded: requested 512 pages, limit is 256 pages"
  # ```
  class MemoryLimitExceeded < Trap
    # Creates a new `MemoryLimitExceeded` trap.
    #
    # - *requested*: Total number of 64KiB pages requested.
    # - *limit*: Maximum number of 64KiB pages permitted.
    def initialize(requested : UInt32, limit : UInt32)
      super("Memory limit exceeded: requested #{requested} pages, limit is #{limit} pages")
    end
  end

  # Raised when a table allocation or growth request exceeds the configured
  # element limit.
  #
  # ```
  # err = Awsm::Error::TableLimitExceeded.new(2048_u32, 1024_u32)
  # err.message # => "Table size limit exceeded: requested 2048 elements, limit is 1024 elements"
  # ```
  class TableLimitExceeded < Trap
    # Creates a new `TableLimitExceeded` trap.
    #
    # - *requested*: Total number of table elements requested.
    # - *limit*: Maximum number of table elements permitted.
    def initialize(requested : UInt32, limit : UInt32)
      super("Table size limit exceeded: requested #{requested} elements, limit is #{limit} elements")
    end
  end

  # Raised when a table read, write, or copy accesses an index outside the
  # table's current size.
  #
  # ```
  # err = Awsm::Error::TableAccessOutOfBounds.new(10_u32, 5_u32)
  # err.message # => "Out of bounds table access: index 10, table size 5"
  # ```
  class TableAccessOutOfBounds < Trap
    # Creates a new `TableAccessOutOfBounds` trap.
    #
    # - *index*: Attempted table element index.
    # - *size*: Current number of elements in the table.
    def initialize(index : UInt32, size : UInt32)
      super("Out of bounds table access: index #{index}, table size #{size}")
    end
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
