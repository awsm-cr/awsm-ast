# Runtime value representations for WebAssembly execution, including operand
# stack values and SIMD vectors.
#
# ```
# val = Awsm::Runtime::Value.i32(42)
# val.as_i32 # => 42
# ```
module Awsm::Runtime
  # Tagged runtime value stored on the WebAssembly operand stack, in locals,
  # globals, tables, and GC objects during execution.
  #
  # Construct values via the typed factory methods (`.i32`, `.i64`, `.f32`,
  # `.f64`, `.v128`, `.func_ref`, `.extern_ref`, `.i31_ref`, `.struct_ref`,
  # `.array_ref`, `.exn_ref`, `.null_ref`) and extract them with the matching
  # type-checked `as_*` accessors.
  #
  # ```
  # a = Awsm::Runtime::Value.i32(10)
  # b = Awsm::Runtime::Value.f64(3.14)
  # a.as_i32 # => 10
  # b.as_f64 # => 3.14
  # ```
  struct Value
    # Discriminant tag identifying the runtime type stored inside a `Value`.
    #
    # ```
    # val = Awsm::Runtime::Value.i64(99_i64)
    # val.kind == Awsm::Runtime::Value::Kind::I64 # => true
    # ```
    enum Kind : UInt8
      I32
      I64
      F32
      F64
      V128
      FuncRef
      ExternRef
      I31Ref
      StructRef
      ArrayRef
      ExnRef
      NullRef
    end

    alias Storage = Int32 | Int64 | Float32 | Float64 | UInt32 | V128

    getter kind : Kind

    # The underlying storage is interpreted according to `kind`.
    @val : Storage

    private def initialize(@kind : Kind, @val : Storage)
    end

    # Factory methods

    # Creates an `i32` runtime `Value`.
    #
    # - *value*: 32-bit signed integer payload.
    # - Returns: A `Value` with `Kind::I32`.
    #
    # ```
    # Awsm::Runtime::Value.i32(42).as_i32 # => 42
    # ```
    def self.i32(value : Int32) : Value
      new(Kind::I32, value)
    end

    # Creates an `i64` runtime `Value`.
    #
    # - *value*: 64-bit signed integer payload.
    # - Returns: A `Value` with `Kind::I64`.
    def self.i64(value : Int64) : Value
      new(Kind::I64, value)
    end

    # Creates an `f32` runtime `Value`.
    #
    # - *value*: 32-bit floating-point payload.
    # - Returns: A `Value` with `Kind::F32`.
    def self.f32(value : Float32) : Value
      new(Kind::F32, value)
    end

    # Creates an `f64` runtime `Value`.
    #
    # - *value*: 64-bit floating-point payload.
    # - Returns: A `Value` with `Kind::F64`.
    def self.f64(value : Float64) : Value
      new(Kind::F64, value)
    end

    # Creates a `v128` SIMD runtime `Value`.
    #
    # - *value*: 128-bit `V128` vector payload.
    # - Returns: A `Value` with `Kind::V128`.
    def self.v128(value : V128) : Value
      new(Kind::V128, value)
    end

    # Creates a `funcref` runtime `Value`.
    #
    # - *index*: Zero-based function index, or `nil` for a null function reference.
    # - Returns: A `Value` with `Kind::FuncRef`.
    def self.func_ref(index : UInt32?) : Value
      # Use 1-based indexing internally: 0 = null, 1 = index 0, 2 = index 1, etc.
      new(Kind::FuncRef, index.nil? ? 0_u32 : index + 1)
    end

    # Creates an `externref` runtime `Value`.
    #
    # - *index*: Zero-based host extern handle index, or `nil` for a null external reference.
    # - Returns: A `Value` with `Kind::ExternRef`.
    def self.extern_ref(index : UInt32?) : Value
      # Use 1-based indexing internally: 0 = null, 1 = index 0, 2 = index 1, etc.
      new(Kind::ExternRef, index.nil? ? 0_u32 : index + 1)
    end

    # Creates a WasmGC `i31ref` runtime `Value` encoding a 31-bit integer.
    #
    # - *value*: Integer whose low 31 bits are stored, or `nil` for a null `i31ref`.
    # - Returns: A `Value` with `Kind::I31Ref`.
    def self.i31_ref(value : Int32?) : Value
      # 0 = null; non-null encodes 31-bit signed int with bit 31 set
      if v = value
        new(Kind::I31Ref, ((v.unsafe_as(UInt32) & 0x7FFF_FFFF_u32) | 0x8000_0000_u32))
      else
        new(Kind::I31Ref, 0_u32)
      end
    end

    # Creates a WasmGC `structref` runtime `Value`.
    #
    # - *addr*: Zero-based GC heap address of the struct instance, or `nil` for null.
    # - Returns: A `Value` with `Kind::StructRef`.
    def self.struct_ref(addr : UInt32?) : Value
      new(Kind::StructRef, addr.nil? ? 0_u32 : addr + 1)
    end

    # Creates a WasmGC `arrayref` runtime `Value`.
    #
    # - *addr*: Zero-based GC heap address of the array instance, or `nil` for null.
    # - Returns: A `Value` with `Kind::ArrayRef`.
    def self.array_ref(addr : UInt32?) : Value
      new(Kind::ArrayRef, addr.nil? ? 0_u32 : addr + 1)
    end

    # Creates an `exnref` runtime `Value` (WebAssembly Exception Handling).
    #
    # - *addr*: Zero-based exception store address, or `nil` for null.
    # - Returns: A `Value` with `Kind::ExnRef`.
    def self.exn_ref(addr : UInt32?) : Value
      new(Kind::ExnRef, addr.nil? ? 0_u32 : addr + 1)
    end

    # Creates a generic null reference `Value` (`Kind::NullRef`).
    #
    # - Returns: A null reference `Value`.
    def self.null_ref : Value
      new(Kind::NullRef, 0_u32)
    end

    # Accessors with type checking

    # Extracts the `Int32` payload, raising `Error::TypeMismatch` if `kind` is
    # not `Kind::I32`.
    #
    # - Returns: The stored `Int32`.
    def as_i32 : Int32
      raise Error::TypeMismatch.new("i32", @kind.to_s) unless @kind.i32?
      @val.as(Int32)
    end

    # Extracts the `Int64` payload, raising `Error::TypeMismatch` if `kind` is
    # not `Kind::I64`.
    #
    # - Returns: The stored `Int64`.
    def as_i64 : Int64
      raise Error::TypeMismatch.new("i64", @kind.to_s) unless @kind.i64?
      @val.as(Int64)
    end

    # Extracts the `Float32` payload, raising `Error::TypeMismatch` if `kind`
    # is not `Kind::F32`.
    #
    # - Returns: The stored `Float32`.
    def as_f32 : Float32
      raise Error::TypeMismatch.new("f32", @kind.to_s) unless @kind.f32?
      @val.as(Float32)
    end

    # Extracts the `Float64` payload, raising `Error::TypeMismatch` if `kind`
    # is not `Kind::F64`.
    #
    # - Returns: The stored `Float64`.
    def as_f64 : Float64
      raise Error::TypeMismatch.new("f64", @kind.to_s) unless @kind.f64?
      @val.as(Float64)
    end

    # Extracts the `V128` payload, raising `Error::TypeMismatch` if `kind` is
    # not `Kind::V128`.
    #
    # - Returns: The stored `V128`.
    def as_v128 : V128
      raise Error::TypeMismatch.new("v128", @kind.to_s) unless @kind.v128?
      @val.as(V128)
    end

    # Extracts the function index from a `Kind::FuncRef` value, returning `nil`
    # for a null function reference. Raises `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Zero-based function index (`UInt32`), or `nil` if null.
    def as_func_ref : UInt32?
      raise Error::TypeMismatch.new("funcref", @kind.to_s) unless @kind.func_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    # Extracts the external handle index from a `Kind::ExternRef` (or
    # `Kind::NullRef`) value, returning `nil` for null. Raises
    # `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Zero-based extern handle index (`UInt32`), or `nil` if null.
    def as_extern_ref : UInt32?
      raise Error::TypeMismatch.new("externref", @kind.to_s) unless @kind.extern_ref? || @kind.null_ref?
      return nil if @kind.null_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    # Extracts the sign-extended 31-bit integer from a `Kind::I31Ref` (or
    # `Kind::NullRef`) value, returning `nil` if null. Raises
    # `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Sign-extended `Int32`, or `nil` if null.
    def as_i31_s : Int32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("i31ref", @kind.to_s) unless @kind.i31_ref?
      raw = @val.as(UInt32)
      return nil if raw == 0_u32
      # Sign-extend 31-bit integer to 32-bit signed
      v = raw & 0x7FFF_FFFF_u32
      ((v << 1).unsafe_as(Int32)) >> 1
    end

    # Extracts the zero-extended 31-bit integer from a `Kind::I31Ref` (or
    # `Kind::NullRef`) value, returning `nil` if null. Raises
    # `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Zero-extended `UInt32`, or `nil` if null.
    def as_i31_u : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("i31ref", @kind.to_s) unless @kind.i31_ref?
      raw = @val.as(UInt32)
      return nil if raw == 0_u32
      raw & 0x7FFF_FFFF_u32
    end

    # Extracts the GC heap address from a `Kind::StructRef` (or `Kind::NullRef`)
    # value, returning `nil` if null. Raises `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Zero-based struct heap address (`UInt32`), or `nil` if null.
    def as_struct_ref : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("structref", @kind.to_s) unless @kind.struct_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    # Extracts the GC heap address from a `Kind::ArrayRef` (or `Kind::NullRef`)
    # value, returning `nil` if null. Raises `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Zero-based array heap address (`UInt32`), or `nil` if null.
    def as_array_ref : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("arrayref", @kind.to_s) unless @kind.array_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    # Extracts the exception store address from a `Kind::ExnRef` (or
    # `Kind::NullRef`) value, returning `nil` if null. Raises
    # `Error::TypeMismatch` for other kinds.
    #
    # - Returns: Zero-based exception address (`UInt32`), or `nil` if null.
    def as_exn_ref : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("exnref", @kind.to_s) unless @kind.exn_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    # Returns `true` if this value represents any null reference (`ref.is_null`).
    #
    # - Returns: `true` for `Kind::NullRef` or any reference kind with a zero
    #   internal encoding; `false` otherwise.
    def is_null_ref? : Bool
      case @kind
      when .null_ref?
        true
      when .func_ref?, .extern_ref?, .i31_ref?, .struct_ref?, .array_ref?, .exn_ref?
        @val.as(UInt32) == 0_u32
      else
        false
      end
    end

    # Compares two reference values for WebAssembly reference equality (`ref.eq`).
    #
    # Two null references of any reference kind are considered equal; non-null
    # references are equal iff both their `kind` and underlying handle match.
    #
    # - *other*: Another `Value` to compare against.
    # - Returns: `true` if equal under `ref.eq`, `false` otherwise.
    def ref_eq?(other : Value) : Bool
      return true if is_null_ref? && other.is_null_ref?
      return false if is_null_ref? || other.is_null_ref?
      @kind == other.kind && @val == other.@val
    end

    # Type predicates

    # Returns `true` if this value has `Kind::I32`.
    #
    # - Returns: `Bool`.
    def i32? : Bool
      @kind.i32?
    end

    # Returns `true` if this value has `Kind::I64`.
    #
    # - Returns: `Bool`.
    def i64? : Bool
      @kind.i64?
    end

    # Returns `true` if this value has `Kind::F32`.
    #
    # - Returns: `Bool`.
    def f32? : Bool
      @kind.f32?
    end

    # Returns `true` if this value has `Kind::F64`.
    #
    # - Returns: `Bool`.
    def f64? : Bool
      @kind.f64?
    end

    # Returns `true` if this value has `Kind::V128`.
    #
    # - Returns: `Bool`.
    def v128? : Bool
      @kind.v128?
    end

    # Returns `true` if this value has `Kind::FuncRef`.
    #
    # - Returns: `Bool`.
    def func_ref? : Bool
      @kind.func_ref?
    end

    # Returns `true` if this value has `Kind::ExternRef`.
    #
    # - Returns: `Bool`.
    def extern_ref? : Bool
      @kind.extern_ref?
    end

    # Writes a human-readable typed representation of this value to *io* (for
    # example, `i32(42)` or `ref(null)`).
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      case @kind
      when .i32?
        io << "i32(" << @val.as(Int32) << ")"
      when .i64?
        io << "i64(" << @val.as(Int64) << ")"
      when .f32?
        io << "f32(" << @val.as(Float32) << ")"
      when .f64?
        io << "f64(" << @val.as(Float64) << ")"
      when .v128?
        @val.as(V128).to_s(io)
      when .func_ref?
        io << "funcref(" << @val.as(UInt32) << ")"
      when .extern_ref?
        io << "externref(" << @val.as(UInt32) << ")"
      when .i31_ref?
        io << "i31ref(" << as_i31_s << ")"
      when .struct_ref?
        io << "structref(" << as_struct_ref << ")"
      when .array_ref?
        io << "arrayref(" << as_array_ref << ")"
      when .exn_ref?
        io << "exnref(" << as_exn_ref << ")"
      when .null_ref?
        io << "ref(null)"
      end
    end

    # Serializes this value to JSON as an object with `"kind"` and `"value"`
    # fields.
    #
    # - *json*: `JSON::Builder` receiving the serialized representation.
    # - Returns: `nil`.
    def to_json(json : JSON::Builder) : Nil
      json.object do
        json.field "kind", @kind.to_s.downcase
        json.field "value" do
          case @kind
          when .i32?
            json.number @val.as(Int32)
          when .i64?
            json.number @val.as(Int64)
          when .f32?
            json.number @val.as(Float32)
          when .f64?
            json.number @val.as(Float64)
          when .v128?
            json.string @val.as(V128).to_s
          when .func_ref?
            if ref = as_func_ref
              json.number ref
            else
              json.null
            end
          when .extern_ref?
            if ref = as_extern_ref
              json.number ref
            else
              json.null
            end
          end
        end
      end
    end
  end
end

# The runtime value type, `Awsm::Runtime::Value`.
alias Awsm::Value = Awsm::Runtime::Value
