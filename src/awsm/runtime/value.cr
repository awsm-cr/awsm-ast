module Awsm::Runtime
  # A WebAssembly value.
  #
  # ```
  # sum = Awsm::Value.i32(40).as_i32 + 2
  # Awsm::Value.f64(1.5).kind               # => Awsm::Runtime::Value::Kind::F64
  # Awsm::Value.extern_ref(7).as_extern_ref # => 7
  # ```
  #
  # References to functions, structs, arrays, exceptions and wait queues are opaque: they
  # come from an instance and can be passed back to one of the same store.
  struct Value
    # What a value is.
    enum Kind : UInt8
      I32
      I64
      F32
      F64
      V128
      FuncRef
      ExternRef
      # A null reference of the `any` hierarchy.
      AnyRef
      I31Ref
      StructRef
      ArrayRef
      ExnRef
      # From the shared-everything-threads proposal.
      WaitQueueRef

      # Whether this is a reference.
      def ref? : Bool
        self >= FuncRef
      end
    end

    getter kind : Kind
    @low : UInt64
    # The upper half of a vector or the word of a reference. A pointer, so that
    # the garbage collector sees the object.
    @word : Void*

    private def initialize(@kind : Kind, @low : UInt64, @word : Void* = Pointer(Void).null)
    end

    def self.i32(value : Int32) : Value
      new(Kind::I32, value.to_u32!.to_u64)
    end

    def self.i64(value : Int64) : Value
      new(Kind::I64, value.to_u64!)
    end

    def self.f32(value : Float32) : Value
      new(Kind::F32, value.unsafe_as(UInt32).to_u64)
    end

    def self.f64(value : Float64) : Value
      new(Kind::F64, value.unsafe_as(UInt64))
    end

    def self.v128(value : V128) : Value
      new(Kind::V128, value.lo, Pointer(Void).new(value.hi))
    end

    # The null reference of a hierarchy: `FuncRef`, `ExternRef`, `AnyRef`, `ExnRef`
    # or `WaitQueueRef`.
    def self.null(kind : Kind) : Value
      raise ArgumentError.new("#{kind} is not a reference") unless kind.ref?
      new(kind, 0_u64)
    end

    # A reference to something of the host, identified by a number of at most
    # 62 bits. Nil makes a null reference.
    def self.extern_ref(id : Int?) : Value
      return null(Kind::ExternRef) unless id
      raise ArgumentError.new("Host references are limited to 62 bits") unless 0 <= id < (1_u64 << 62)
      reference(Kind::ExternRef, id.to_u64 << 2 | 2)
    end

    # An unboxed 31-bit integer. The top bit of *value* is ignored.
    def self.i31_ref(value : Int32) : Value
      reference(Kind::I31Ref, (value.to_u32! << 1 | 1).to_u64)
    end

    # :nodoc:
    def self.reference(kind : Kind, word : UInt64) : Value
      new(kind, 0_u64, Pointer(Void).new(word))
    end

    # :nodoc:
    def self.bits(kind : Kind, low : UInt64, high : UInt64) : Value
      new(kind, low, Pointer(Void).new(high))
    end

    {% for name, type in {i32: Int32, i64: Int64, f32: Float32, f64: Float64} %}
      # The number, or `Error::TypeMismatch` if this is not an {{name}}.
      def as_{{name}} : {{type}}
        check(Kind::{{name.stringify.upcase.id}})
        {% if name.stringify.ends_with?("32") %} @low.to_u32!.unsafe_as({{type}}) {% else %} @low.unsafe_as({{type}}) {% end %}
      end
    {% end %}

    # The vector, or `Error::TypeMismatch` if this is not a v128.
    def as_v128 : V128
      check(Kind::V128)
      V128.new(@low, @word.address)
    end

    # The number given to `.extern_ref`, or nil for a null reference.
    def as_extern_ref : UInt64?
      check(Kind::ExternRef)
      return if null?
      raise Error::TypeMismatch.new("host reference", "internal reference") unless @word.address & 3 == 2
      @word.address >> 2
    end

    # The integer of an i31 reference, sign extended.
    def as_i31_s : Int32
      check(Kind::I31Ref)
      @word.address.to_i32! >> 1
    end

    # The integer of an i31 reference, zero extended.
    def as_i31_u : UInt32
      check(Kind::I31Ref)
      @word.address.to_u32! >> 1
    end

    # Whether this is a null reference.
    def null? : Bool
      @kind.ref? && @word.null?
    end

    # :nodoc:
    #
    # The word of a reference, or the lower half of a number.
    def low_bits : UInt64
      @kind.ref? ? @word.address : @low
    end

    # :nodoc:
    def high_bits : UInt64
      @kind.v128? ? @word.address : 0_u64
    end

    private def check(kind : Kind) : Nil
      raise Error::TypeMismatch.new(kind.to_s.downcase, @kind.to_s.downcase) unless @kind == kind
    end

    def inspect(io : IO) : Nil
      to_s(io)
    end

    def to_s(io : IO) : Nil
      case @kind
      when .i32?  then io << "i32(" << as_i32 << ')'
      when .i64?  then io << "i64(" << as_i64 << ')'
      when .f32?  then io << "f32(" << as_f32 << ')'
      when .f64?  then io << "f64(" << as_f64 << ')'
      when .v128? then as_v128.to_s(io)
      else
        io << @kind.to_s.downcase << '('
        if null?
          io << "null"
        elsif @kind.i31_ref?
          io << as_i31_s
        elsif @kind.extern_ref? && @word.address & 3 == 2
          io << as_extern_ref
        else
          io << "0x"
          @word.address.to_s(io, 16)
        end
        io << ')'
      end
    end
  end
end

alias Awsm::Value = Awsm::Runtime::Value
