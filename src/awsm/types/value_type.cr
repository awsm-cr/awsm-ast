module Awsm::Types
  # Abstract heap types. Each member's value is its one-byte binary encoding.
  #
  # The two for wait queues are from the shared-everything-threads proposal, with the
  # numbers that V8 and Binaryen use.
  enum AbstractHeapType : UInt8
    NoWaitQueue = 0x5B
    WaitQueue   = 0x5C
    Exn         = 0x69
    Array       = 0x6A
    Struct      = 0x6B
    I31         = 0x6C
    Eq          = 0x6D
    Any         = 0x6E
    Extern      = 0x6F
    Func        = 0x70
    None        = 0x71
    NoExtern    = 0x72
    NoFunc      = 0x73
    NoExn       = 0x74

    # Text format keyword, for example `"nofunc"`.
    def to_wat : String
      to_s.downcase
    end

    # Parses a text format heap type keyword, or returns `nil`.
    def self.from_wat(name : String) : AbstractHeapType?
      each { |type| return type if type.to_wat == name }
      nil
    end

    # Text format shorthand for the nullable reference to this heap type,
    # for example `"funcref"` or `"nullfuncref"`.
    def shorthand : String
      case self
      in Exn, Array, Struct, I31, Eq, Any, Extern, Func, WaitQueue then "#{to_wat}ref"
      in None                                                      then "nullref"
      in NoExtern                                                  then "nullexternref"
      in NoFunc                                                    then "nullfuncref"
      in NoExn                                                     then "nullexnref"
      in NoWaitQueue                                               then "nullwaitqueueref"
      end
    end

    # The top type of the hierarchy this type belongs to: `Any`, `Func`,
    # `Extern`, `Exn` or `WaitQueue`.
    def top : AbstractHeapType
      case self
      in Any, Eq, I31, Struct, Array, None then Any
      in Func, NoFunc                      then Func
      in Extern, NoExtern                  then Extern
      in Exn, NoExn                        then Exn
      in WaitQueue, NoWaitQueue            then WaitQueue
      end
    end

    # The bottom type of the hierarchy this type belongs to.
    def bottom : AbstractHeapType
      case top
      when Func      then NoFunc
      when Extern    then NoExtern
      when Exn       then NoExn
      when WaitQueue then NoWaitQueue
      else                None
      end
    end

    # Whether this type is one of the five uninhabited bottom types.
    def bottom? : Bool
      self == bottom
    end

    # Whether this abstract type is a subtype of *other*.
    def subtype_of?(other : AbstractHeapType) : Bool
      return true if self == other
      return false unless top == other.top
      bottom? || other == top || (other.eq? && (i31? || struct? || array?))
    end
  end

  # Whether something may be used by several threads at once, as in the
  # shared-everything-threads proposal. Shared and unshared types are never
  # subtypes of each other.
  enum Sharedness : UInt8
    Unshared
    Shared
    # Matches both. It only arises while validating unreachable code.
    Either

    # Whether something of this sharedness can be used where *expected* is.
    def matches?(expected : Sharedness) : Bool
      self == expected || either?
    end
  end

  # The type a reference points to: an abstract heap type or an index into the
  # module's type section.
  #
  # ```
  # Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::Func).to_s # => "func"
  # Awsm::Types::HeapType.concrete(3_u32).to_s                               # => "3"
  # Awsm::Types::HeapType.abstract(:any, :shared).to_s                       # => "(shared any)"
  # ```
  struct HeapType
    # Code of `HeapType.bottom`; outside the range of real encodings.
    private BOTTOM_CODE = Int64::MIN

    # Distance between the codes of the same abstract type for each `Sharedness`.
    private SHARE_STEP = 0x100_i64

    # The signed 33-bit integer used by the binary format: a type index when
    # it is not negative, an abstract heap type otherwise. Shared abstract types
    # take two bytes in the binary format, and have a number below -128 here.
    getter code : Int64

    protected def initialize(@code : Int64)
    end

    # Creates an abstract heap type.
    def self.abstract(type : AbstractHeapType, sharedness : Sharedness = Sharedness::Unshared) : HeapType
      new(type.value.to_i64 - 0x80 - SHARE_STEP * sharedness.value)
    end

    # Creates a reference to the type at *index* in the type section.
    def self.concrete(index : UInt32) : HeapType
      new(index.to_i64)
    end

    # The heap type below every other one. It only arises while validating
    # unreachable code and has no encoding.
    def self.bottom : HeapType
      new(BOTTOM_CODE)
    end

    # The abstract heap type, or `nil` for a concrete or bottom one.
    def abstract_type : AbstractHeapType?
      AbstractHeapType.from_value(((@code + 0x80) & 0xFF).to_u8) if abstract?
    end

    # Sharedness of an abstract type or the bottom type, or `nil` for a concrete
    # type, for which it is part of the definition.
    def sharedness : Sharedness?
      return Sharedness::Either if bottom?
      Sharedness.from_value(((-1 - @code) // SHARE_STEP).to_u8) if abstract?
    end

    # The type section index, or `nil` for an abstract or bottom type.
    def type_index : UInt32?
      @code.to_u32 if concrete?
    end

    # Whether this is an abstract heap type.
    def abstract? : Bool
      @code < 0 && !bottom?
    end

    # Whether this refers to a type section entry.
    def concrete? : Bool
      @code >= 0
    end

    # Whether this is `HeapType.bottom`.
    def bottom? : Bool
      @code == BOTTOM_CODE
    end

    # Writes the text format form: a keyword or an index.
    def to_s(io : IO) : Nil
      if type = abstract_type
        case sharedness.not_nil!
        in .unshared? then io << type.to_wat
        in .shared?   then io << "(shared " << type.to_wat << ')'
        in .either?   then io << "(shared? " << type.to_wat << ')'
        end
      elsif bottom?
        io << "bot"
      else
        io << @code
      end
    end
  end

  # A reference type: a heap type plus nullability.
  #
  # ```
  # type = Awsm::Types::RefType.new(Awsm::Types::HeapType.concrete(1_u32), nullable: false)
  # type.to_s # => "(ref 1)"
  # ```
  struct RefType
    # What the reference points to.
    getter heap_type : HeapType
    # Whether `ref.null` belongs to this type.
    getter? nullable : Bool

    # Creates a reference to *heap_type*.
    def initialize(@heap_type : HeapType, @nullable : Bool = true)
    end

    # Creates a reference to an abstract heap type.
    def self.new(type : AbstractHeapType, nullable : Bool = true, sharedness : Sharedness = Sharedness::Unshared) : self
      new(HeapType.abstract(type, sharedness), nullable)
    end

    # The same type with the given nullability.
    def with_nullable(nullable : Bool) : RefType
      RefType.new(@heap_type, nullable)
    end

    # Writes the text format form, using the shorthand where one exists.
    def to_s(io : IO) : Nil
      if @nullable && @heap_type.sharedness.try(&.unshared?) && (type = @heap_type.abstract_type)
        io << type.shorthand
      else
        io << (@nullable ? "(ref null " : "(ref ") << @heap_type << ')'
      end
    end
  end

  # A WebAssembly value type: a number, a vector or any reference type.
  #
  # Number, vector and shorthand reference types are available as constants.
  # Other references are built with `ValueType.ref`.
  #
  # ```
  # Awsm::Types::ValueType::I32.i32?                        # => true
  # Awsm::Types::ValueType::FuncRef.ref_type                # => funcref
  # Awsm::Types::ValueType.ref(0_u32, nullable: false).to_s # => "(ref 0)"
  # ```
  struct ValueType
    private REF        = 0x64_u8
    private REF_NULL   = 0x63_u8
    private BOTTOM_TAG =    0_u8

    @tag : UInt8
    @heap_type : HeapType

    protected def initialize(@tag : UInt8, @heap_type : HeapType = HeapType.concrete(0_u32))
    end

    # Creates the value type for *type*.
    def self.ref(type : RefType) : ValueType
      new(type.nullable? ? REF_NULL : REF, type.heap_type)
    end

    # Creates a reference to *heap_type*.
    def self.ref(heap_type : HeapType, nullable : Bool = true) : ValueType
      ref(RefType.new(heap_type, nullable))
    end

    # Creates a reference to an abstract heap type.
    def self.ref(type : AbstractHeapType, nullable : Bool = true, sharedness : Sharedness = Sharedness::Unshared) : ValueType
      ref(HeapType.abstract(type, sharedness), nullable)
    end

    # Creates a reference to the type section entry at *type_index*.
    def self.ref(type_index : UInt32, nullable : Bool = true) : ValueType
      ref(HeapType.concrete(type_index), nullable)
    end

    # The type below every other one. It only arises while validating
    # unreachable code and has no encoding.
    def self.bottom : ValueType
      new(BOTTOM_TAG)
    end

    # Decodes a type that has a one-byte encoding: a number, a vector or a
    # nullable reference to an abstract heap type. Raises
    # `Error::ParseError` for any other byte.
    def self.from_byte(byte : UInt8) : ValueType
      return new(byte) if 0x7B <= byte <= 0x7F
      if type = AbstractHeapType.from_value?(byte)
        return ref(type)
      end
      raise Error::ParseError.new("Invalid value type: 0x#{byte.to_s(16)}")
    end

    I32  = new(0x7F_u8)
    I64  = new(0x7E_u8)
    F32  = new(0x7D_u8)
    F64  = new(0x7C_u8)
    V128 = new(0x7B_u8)

    FuncRef          = ref(AbstractHeapType::Func)
    ExternRef        = ref(AbstractHeapType::Extern)
    AnyRef           = ref(AbstractHeapType::Any)
    EqRef            = ref(AbstractHeapType::Eq)
    I31Ref           = ref(AbstractHeapType::I31)
    StructRef        = ref(AbstractHeapType::Struct)
    ArrayRef         = ref(AbstractHeapType::Array)
    ExnRef           = ref(AbstractHeapType::Exn)
    NullRef          = ref(AbstractHeapType::None)
    NullExternRef    = ref(AbstractHeapType::NoExtern)
    NullFuncRef      = ref(AbstractHeapType::NoFunc)
    NullExnRef       = ref(AbstractHeapType::NoExn)
    WaitQueueRef     = ref(AbstractHeapType::WaitQueue)
    NullWaitQueueRef = ref(AbstractHeapType::NoWaitQueue)

    {% for name, tag in {i32: 0x7F, i64: 0x7E, f32: 0x7D, f64: 0x7C, v128: 0x7B} %}
      # Whether this is `{{name}}`.
      def {{name}}? : Bool
        @tag == {{tag}}
      end
    {% end %}

    {% for name, heap in {func: "Func", extern: "Extern", any: "Any", eq: "Eq", i31: "I31", struct: "Struct",
                          array: "Array", exn: "Exn", null: "None", null_extern: "NoExtern",
                          null_func: "NoFunc", null_exn: "NoExn", wait_queue: "WaitQueue",
                          null_wait_queue: "NoWaitQueue"} %}
      # Whether this is exactly the nullable reference to the abstract
      # `{{heap.id}}` heap type.
      def {{name.id}}_ref? : Bool
        @tag == REF_NULL && @heap_type == HeapType.abstract(AbstractHeapType::{{heap.id}})
      end
    {% end %}

    # Whether this is any reference type.
    def reference? : Bool
      @tag == REF || @tag == REF_NULL
    end

    # Whether this is `i32`, `i64`, `f32` or `f64`.
    def number? : Bool
      0x7C <= @tag <= 0x7F
    end

    # Whether this is `ValueType.bottom`.
    def bottom? : Bool
      @tag == BOTTOM_TAG
    end

    # The reference type, or `nil` when this is not a reference.
    def ref_type : RefType?
      RefType.new(@heap_type, @tag == REF_NULL) if reference?
    end

    # The reference type. Raises `Error::ValidationError` when this is not a
    # reference.
    def ref_type! : RefType
      ref_type || raise Error::ValidationError.new("Not a reference type: #{self}")
    end

    # Whether locals of this type start out initialized. Only non-nullable
    # references have no default value.
    def defaultable? : Bool
      @tag != REF
    end

    # The one-byte encoding accepted by `ValueType.from_byte`. Raises
    # `Error::ParseError` for a type that needs more than one byte.
    def to_byte : UInt8
      return @tag if number? || v128?
      if @tag == REF_NULL && @heap_type.sharedness.try(&.unshared?) && (type = @heap_type.abstract_type)
        return type.value
      end
      raise Error::ParseError.new("#{self} has no one-byte encoding")
    end

    # Writes the text format form.
    def to_s(io : IO) : Nil
      if type = ref_type
        io << type
      else
        io << case @tag
        when 0x7F then "i32"
        when 0x7E then "i64"
        when 0x7D then "f32"
        when 0x7C then "f64"
        when 0x7B then "v128"
        else           "bot"
        end
      end
    end
  end
end
