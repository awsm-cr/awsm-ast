module Awsm::Types
  # Size limits of a memory (in 64 KiB pages) or a table (in elements).
  struct Limits
    # Initial size.
    getter min : UInt64
    # Largest size it may grow to, if bounded.
    getter max : UInt64?
    # Whether addresses are `i64` instead of `i32`.
    getter? memory64 : Bool

    # Creates limits. Negative sizes raise `Error::ValidationError`.
    def initialize(min : Int, max : Int? = nil, @memory64 : Bool = false)
      if min < 0 || (max && max < 0)
        raise Error::ValidationError.new("Limits must not be negative")
      end
      @min = min.to_u64
      @max = max.try(&.to_u64)
    end

    # The type of addresses into the memory or table.
    def index_type : ValueType
      @memory64 ? ValueType::I64 : ValueType::I32
    end

    # Writes the limits in text format order: address type, minimum, maximum.
    def to_s(io : IO) : Nil
      io << "i64 " if @memory64
      io << @min
      @max.try { |max| io << ' ' << max }
    end
  end

  # The type of a linear memory.
  struct MemType
    # Size limits in pages.
    getter limits : Limits
    # Whether several threads may access the memory at the same time.
    getter? shared : Bool

    # Creates a memory type.
    def initialize(@limits : Limits, @shared : Bool = false)
    end

    # Whether the memory uses 64-bit addresses.
    def memory64? : Bool
      @limits.memory64?
    end

    # The type of addresses into the memory.
    def index_type : ValueType
      @limits.index_type
    end

    # Writes the text format form, for example `1 2` or `1 2 shared`.
    def to_s(io : IO) : Nil
      io << @limits
      io << " shared" if shared?
    end
  end

  # The type of a table.
  struct TableType
    # Size limits in elements.
    getter limits : Limits
    # Reference type of the elements.
    getter elem_type : ValueType
    # Whether several threads may use the table at the same time.
    getter? shared : Bool

    # Creates a table type.
    def initialize(@limits : Limits, @elem_type : ValueType, @shared : Bool = false)
    end

    # Whether the table uses 64-bit indices.
    def memory64? : Bool
      @limits.memory64?
    end

    # The type of indices into the table.
    def index_type : ValueType
      @limits.index_type
    end

    # Writes the text format form, for example `1 2 funcref`.
    def to_s(io : IO) : Nil
      io << "shared " if shared?
      io << @limits << ' ' << @elem_type
    end
  end

  # The type of a global variable.
  struct GlobalType
    # Type of the value it holds.
    getter value_type : ValueType
    # Whether it can be assigned.
    getter mutable : Bool
    # Whether several threads may use the global at the same time.
    getter? shared : Bool
    # Whether every thread has a value of its own.
    getter? thread_local : Bool

    # Creates a global type. One that is both *shared* and *thread_local* raises
    # `Error::ValidationError`.
    def initialize(@value_type : ValueType, @mutable : Bool, @shared : Bool = false, @thread_local : Bool = false)
      raise Error::ValidationError.new("a global is either shared or thread-local") if shared && thread_local
    end

    # Writes the text format form, for example `(mut i32)`, `(shared mut i32)` or
    # `(thread_local mut i32)`.
    def to_s(io : IO) : Nil
      parentheses = @mutable || shared? || thread_local?
      io << '(' if parentheses
      io << "shared " if shared?
      io << "thread_local " if thread_local?
      io << "mut " if @mutable
      io << @value_type
      io << ')' if parentheses
    end
  end

  # The type of an exception tag.
  struct TagType
    # Type section index of the function type whose parameters are the
    # exception's payload.
    getter type_idx : UInt32

    # Creates a tag type.
    def initialize(@type_idx : UInt32)
    end
  end

  # The kinds of definition a module can import and export. Each member's
  # value is its binary encoding.
  enum ExternalKind : UInt8
    Function = 0x00
    Table    = 0x01
    Memory   = 0x02
    Global   = 0x03
    Tag      = 0x04

    # Decodes a kind. Raises `Error::ParseError` for an unknown byte.
    def self.from_byte(byte : UInt8) : ExternalKind
      from_value?(byte) || raise Error::ParseError.new("Invalid external kind: 0x#{byte.to_s(16)}")
    end

    # Text format keyword.
    def to_wat : String
      function? ? "func" : to_s.downcase
    end
  end
end
