# Core WebAssembly type system definitions.
#
# This module contains the fundamental type definitions used throughout
# the WebAssembly specification, including value types, function signatures,
# memory and table limits, and import/export descriptors.
#
# ```
# sig = Awsm::Types::FuncType.new(
#   [Awsm::Types::ValueType::I32, Awsm::Types::ValueType::I32],
#   [Awsm::Types::ValueType::I32]
# )
# sig.to_s # => "func [i32, i32] -> [i32]"
# ```
module Awsm::Types
  # WebAssembly value types.
  #
  # Value types classify individual values in WebAssembly. They are used
  # to specify the types of local variables, parameters, results, and
  # elements stored in tables and memory.
  #
  # ```
  # # Parse a value type from a byte
  # vt = Awsm::Types::ValueType.from_byte(0x7F_u8) # => ValueType::I32
  #
  # # Convert to WAT text format
  # vt.to_s # => "i32"
  # ```
  enum ValueType : UInt8
    # 32-bit integer type
    I32 = 0x7F
    # 64-bit integer type
    I64 = 0x7E
    # 32-bit floating point type
    F32 = 0x7D
    # 64-bit floating point type
    F64 = 0x7C
    # 128-bit vector type (SIMD)
    V128 = 0x7B
    # Wasm 3.0 abstract reference types
    NullExnRef    = 0x74
    NullFuncRef   = 0x73
    NullExternRef = 0x72
    NullRef       = 0x71
    # Function reference type
    FuncRef = 0x70
    # External reference type
    ExternRef = 0x6F
    # WasmGC & Exception Handling reference types
    AnyRef    = 0x6E
    EqRef     = 0x6D
    I31Ref    = 0x6C
    StructRef = 0x6B
    ArrayRef  = 0x6A
    ExnRef    = 0x69
    # Concrete typed reference placeholders
    TypedRef     = 0x64
    TypedRefNull = 0x63

    # Parses a value type from its WebAssembly binary encoding *byte*.
    #
    # Raises `Error::ParseError` if the byte does not represent a valid value type.
    #
    # - *byte*: Binary value type opcode byte.
    # - Returns: The matching `ValueType` enum member.
    #
    # ```
    # Awsm::Types::ValueType.from_byte(0x7F_u8) # => ValueType::I32
    # Awsm::Types::ValueType.from_byte(0xFF_u8) # raises Awsm::Error::ParseError
    # ```
    def self.from_byte(byte : UInt8) : ValueType
      ValueType.new(byte)
    rescue
      raise Error::ParseError.new("Invalid value type: 0x#{byte.to_s(16)}")
    end

    # Writes the WAT name of this value type to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << to_s
    end

    # Converts the value type to its WebAssembly Text (WAT) format string.
    #
    # - Returns: The WAT keyword for this value type (for example, `"i32"` or `"funcref"`).
    #
    # ```
    # Awsm::Types::ValueType::I32.to_s       # => "i32"
    # Awsm::Types::ValueType::FuncRef.to_s   # => "funcref"
    # Awsm::Types::ValueType::ExternRef.to_s # => "externref"
    # ```
    def to_s : String
      case self
      when .i32?             then "i32"
      when .i64?             then "i64"
      when .f32?             then "f32"
      when .f64?             then "f64"
      when .v128?            then "v128"
      when .func_ref?        then "funcref"
      when .extern_ref?      then "externref"
      when .any_ref?         then "anyref"
      when .eq_ref?          then "eqref"
      when .i31_ref?         then "i31ref"
      when .struct_ref?      then "structref"
      when .array_ref?       then "arrayref"
      when .exn_ref?         then "exnref"
      when .null_ref?        then "nullref"
      when .null_extern_ref? then "nullexternref"
      when .null_func_ref?   then "nullfuncref"
      when .null_exn_ref?    then "nullexnref"
      when .typed_ref?       then "ref"
      when .typed_ref_null?  then "ref null"
      else                        "unknown"
      end
    end

    # Returns `true` if this value type is any WebAssembly reference type
    # (including abstract, GC, exception, and concrete typed references), or
    # `false` for numeric and vector types.
    #
    # - Returns: `true` for reference types, `false` otherwise.
    def reference? : Bool
      case self
      when .func_ref?, .extern_ref?, .any_ref?, .eq_ref?, .i31_ref?,
           .struct_ref?, .array_ref?, .exn_ref?, .null_ref?, .null_extern_ref?,
           .null_func_ref?, .null_exn_ref?, .typed_ref?, .typed_ref_null?
        true
      else
        false
      end
    end
  end

  # A sequence of value types representing function parameters or results.
  #
  # Result types are used to specify the signature of WebAssembly functions,
  # blocks, loops, and if statements. They can be empty, single-valued, or
  # multi-valued (in WebAssembly 1.0+).
  #
  # ```
  # # Empty result (no values)
  # empty = Awsm::Types::ResultType.empty
  #
  # # Single i32 result
  # single = Awsm::Types::ResultType.new([Awsm::Types::ValueType::I32])
  #
  # # Multiple results
  # multi = Awsm::Types::ResultType.new([Awsm::Types::ValueType::I32, Awsm::Types::ValueType::I64])
  # ```
  struct ResultType
    include Indexable(ValueType)

    getter types : Array(ValueType)

    # Creates a new result type with the given value *types*.
    #
    # - *types*: Ordered list of `ValueType`s (defaults to an empty array).
    def initialize(@types = [] of ValueType)
    end

    # Creates an empty result type (no values).
    #
    # - Returns: A `ResultType` with zero value types.
    def self.empty : ResultType
      new
    end

    # Returns the number of value types in this result type.
    #
    # - Returns: Element count as an `Int32`.
    def size : Int32
      @types.size
    end

    # Returns the `ValueType` at *index* without bounds checking.
    #
    # Required by `Indexable(ValueType)`.
    #
    # - *index*: Zero-based element index.
    # - Returns: The `ValueType` at *index*.
    def unsafe_fetch(index : Int) : ValueType
      @types.unsafe_fetch(index)
    end

    # Returns `true` if *other* has the exact same sequence of value types.
    #
    # - *other*: Another `ResultType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : ResultType) : Bool
      @types == other.types
    end

    # Writes a bracketed, comma-separated representation of the value types to
    # *io* (for example, `[i32, i64]`).
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "["
      @types.join(io, ", ")
      io << "]"
    end
  end

  # Function type signature.
  #
  # Describes the signature of a WebAssembly function, including its parameter
  # types and result types. Function types are used to validate function calls
  # and ensure type safety.
  #
  # ```
  # # Function with no parameters returning i32
  # func_type = Awsm::Types::FuncType.new([] of Awsm::Types::ValueType, [Awsm::Types::ValueType::I32])
  #
  # # Function taking i32, i64 and returning f64
  # func_type = Awsm::Types::FuncType.new(
  #   [Awsm::Types::ValueType::I32, Awsm::Types::ValueType::I64],
  #   [Awsm::Types::ValueType::F64]
  # )
  # ```
  struct FuncType
    include Comparable(FuncType)

    # Parameter types of the function
    getter params : ResultType
    # Result types of the function
    getter results : ResultType

    # Creates a new function type with the given *params* and *results* `ResultType`s.
    #
    # - *params*: Parameter `ResultType`.
    # - *results*: Result `ResultType`.
    def initialize(@params, @results)
    end

    # Creates a new function type from arrays of parameter and result value types.
    #
    # - *params*: Array of parameter `ValueType`s.
    # - *results*: Array of result `ValueType`s.
    # - Returns: A new `FuncType`.
    def self.new(params : Array(ValueType), results : Array(ValueType))
      new(ResultType.new(params), ResultType.new(results))
    end

    # Compares this function type lexicographically with *other* by parameter
    # types first, then by result types.
    #
    # - *other*: Another `FuncType` to compare against.
    # - Returns: Negative, zero, or positive `Int32` for `<`, `==`, or `>`.
    def <=>(other : FuncType) : Int32
      cmp = @params.types <=> other.params.types
      return cmp unless cmp == 0
      @results.types <=> other.results.types
    end

    # Returns `true` if *other* has identical parameter and result types.
    #
    # - *other*: Another `FuncType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : FuncType) : Bool
      @params == other.params && @results == other.results
    end

    # Writes a human-readable function signature to *io* (for example,
    # `func [i32] -> [i64]`).
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "func "
      @params.to_s(io)
      io << " -> "
      @results.to_s(io)
    end
  end

  # Size limits for resizable storage (memory and tables).
  #
  # Limits specify the minimum size and optional maximum size for memories
  # and tables. The minimum is required and must be provided at creation time.
  # The maximum is optional but if provided constrains growth operations.
  #
  # Units are pages (64KiB) for memories and elements for tables.
  #
  # ```
  # # Memory with minimum 1 page, no maximum (can grow indefinitely)
  # limits = Awsm::Types::Limits.new(min: 1)
  #
  # # Memory with minimum 1 page, maximum 10 pages
  # limits = Awsm::Types::Limits.new(min: 1, max: 10)
  # ```
  struct Limits
    # Minimum size (in pages for memory, elements for tables)
    getter min : UInt64
    # Maximum size (optional, `nil` means no limit)
    getter max : UInt64?
    # Whether this uses 64-bit addressing (memory64 / table64)
    getter? memory64 : Bool
    # Whether this memory is shared (threads proposal)
    getter? shared : Bool

    # Creates a new limits specification.
    #
    # - *min*: Minimum required size.
    # - *max*: Optional maximum size (defaults to `nil` for unlimited growth).
    # - *memory64*: Whether 64-bit index addressing is used (Wasm 3.0).
    # - *shared*: Whether memory is shared across threads.
    def initialize(min : Int, max : Int? = nil, @memory64 : Bool = false, @shared : Bool = false)
      @min = min.to_u64
      @max = max.try(&.to_u64)
    end

    # Returns `true` if *other* has identical minimum, maximum, memory64, and
    # shared settings.
    #
    # - *other*: Another `Limits` instance to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : Limits) : Bool
      @min == other.min && @max == other.max && @memory64 == other.memory64? && @shared == other.shared?
    end

    # Writes a human-readable summary of these limits to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "limits("
      io << "i64, " if @memory64
      io << "min=#{@min}"
      if m = @max
        io << ", max=#{m}"
      end
      io << ", shared" if @shared
      io << ")"
    end
  end

  # WebAssembly linear memory type.
  #
  # Defines the size constraints for a linear memory. Memories are measured
  # in pages, where each page is 64KiB (65,536 bytes).
  #
  # ```
  # # Memory with initial size of 1 page (64KiB)
  # mem_type = Awsm::Types::MemType.new(Awsm::Types::Limits.new(min: 1))
  #
  # # Memory with 1 page minimum, 10 pages maximum (640KiB max)
  # mem_type = Awsm::Types::MemType.new(Awsm::Types::Limits.new(min: 1, max: 10))
  # ```
  struct MemType
    # Size limits for this memory
    getter limits : Limits

    # Creates a new memory type with the given size *limits*.
    #
    # - *limits*: Size and addressing constraints for the memory.
    def initialize(@limits)
    end

    # Returns `true` if this memory uses 64-bit addressing (`memory64`).
    #
    # - Returns: `true` for 64-bit memory, `false` for 32-bit memory.
    def memory64? : Bool
      @limits.memory64?
    end

    # Returns the WebAssembly index value type for this memory (`ValueType::I64`
    # for memory64, `ValueType::I32` otherwise).
    #
    # - Returns: `ValueType::I64` or `ValueType::I32`.
    def index_type : ValueType
      @limits.memory64? ? ValueType::I64 : ValueType::I32
    end

    # Returns `true` if *other* has identical memory limits.
    #
    # - *other*: Another `MemType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : MemType) : Bool
      @limits == other.limits
    end

    # Writes a human-readable description of this memory type to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "memory "
      @limits.to_s(io)
    end
  end

  # WebAssembly table type.
  #
  # Tables are arrays of opaque values (typically function references or external
  # references). They enable indirect function calls and reference type storage.
  #
  # ```
  # # Table of function references, initially 10 elements
  # table_type = Awsm::Types::TableType.new(
  #   Awsm::Types::Limits.new(min: 10),
  #   Awsm::Types::ValueType::FuncRef
  # )
  #
  # # Table with maximum size constraint
  # table_type = Awsm::Types::TableType.new(
  #   Awsm::Types::Limits.new(min: 10, max: 100),
  #   Awsm::Types::ValueType::FuncRef
  # )
  # ```
  struct TableType
    # Size limits for this table
    getter limits : Limits
    # Type of elements stored in the table (typically FuncRef or ExternRef)
    getter elem_type : ValueType

    # Creates a new table type.
    #
    # - *limits*: Size constraints for the table.
    # - *elem_type*: Type of references stored in the table.
    def initialize(@limits, @elem_type)
    end

    # Returns `true` if this table uses 64-bit indexing (`table64`).
    #
    # - Returns: `true` for 64-bit indexed tables, `false` for 32-bit tables.
    def memory64? : Bool
      @limits.memory64?
    end

    # Returns the WebAssembly index value type for this table (`ValueType::I64`
    # for table64, `ValueType::I32` otherwise).
    #
    # - Returns: `ValueType::I64` or `ValueType::I32`.
    def index_type : ValueType
      @limits.memory64? ? ValueType::I64 : ValueType::I32
    end

    # Returns `true` if *other* has identical limits and element type.
    #
    # - *other*: Another `TableType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : TableType) : Bool
      @limits == other.limits && @elem_type == other.elem_type
    end

    # Writes a human-readable description of this table type to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "table "
      @elem_type.to_s(io)
      io << " "
      @limits.to_s(io)
    end
  end

  # WebAssembly global variable type.
  #
  # Globals hold a single value that persists across function calls. They can
  # be either mutable or immutable (constant).
  #
  # ```
  # # Immutable i32 global (constant)
  # global_type = Awsm::Types::GlobalType.new(Awsm::Types::ValueType::I32, mutable: false)
  #
  # # Mutable i64 global (variable)
  # global_type = Awsm::Types::GlobalType.new(Awsm::Types::ValueType::I64, mutable: true)
  # ```
  struct GlobalType
    # Type of value stored in the global
    getter value_type : ValueType
    # Whether the global can be modified after initialization
    getter mutable : Bool

    # Creates a new global type.
    #
    # - *value_type*: The type of value this global holds.
    # - *mutable*: Whether the global value can be modified after initialization.
    def initialize(@value_type, @mutable)
    end

    # Returns `true` if *other* has the same value type and mutability.
    #
    # - *other*: Another `GlobalType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : GlobalType) : Bool
      @value_type == other.value_type && @mutable == other.mutable
    end

    # Writes a human-readable description of this global type to *io* (for
    # example, `global (mut i32)` or `global i64`).
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "global "
      io << "(mut " if @mutable
      @value_type.to_s(io)
      io << ")" if @mutable
    end
  end

  # Kind of external definition (for imports and exports).
  #
  # WebAssembly modules can import and export various kinds of definitions.
  # This enum identifies which kind of definition is being imported or exported.
  #
  # ```
  # # Parse from binary format
  # kind = Awsm::Types::ExternalKind.from_byte(0x00_u8) # => ExternalKind::Function
  #
  # # Convert to WAT text format
  # kind.to_s # => "func"
  # ```
  enum ExternalKind : UInt8
    # A function import or export
    Function = 0x00
    # A table import or export
    Table = 0x01
    # A memory import or export
    Memory = 0x02
    # A global import or export
    Global = 0x03
    # An exception tag import or export (Wasm 3.0)
    Tag = 0x04

    # Parses an external kind from its binary encoding *byte*.
    #
    # Raises `Error::ParseError` if the byte does not represent a valid external kind.
    #
    # - *byte*: Binary external kind tag byte.
    # - Returns: The matching `ExternalKind` enum member.
    #
    # ```
    # Awsm::Types::ExternalKind.from_byte(0x00_u8) # => ExternalKind::Function
    # Awsm::Types::ExternalKind.from_byte(0xFF_u8) # raises Awsm::Error::ParseError
    # ```
    def self.from_byte(byte : UInt8) : ExternalKind
      ExternalKind.new(byte)
    rescue
      raise Error::ParseError.new("Invalid external kind: 0x#{byte.to_s(16)}")
    end

    # Writes the WebAssembly Text (WAT) keyword for this external kind to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    #
    # ```
    # Awsm::Types::ExternalKind::Function.to_s # => "func"
    # Awsm::Types::ExternalKind::Memory.to_s   # => "memory"
    # ```
    def to_s(io : IO) : Nil
      case self
      when .function? then io << "func"
      when .table?    then io << "table"
      when .memory?   then io << "memory"
      when .global?   then io << "global"
      when .tag?      then io << "tag"
      end
    end
  end
end
