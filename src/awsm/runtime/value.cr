module Awsm::Runtime
  # Runtime value - represents a value on the operand stack during execution
  struct Value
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
    def self.i32(value : Int32) : Value
      new(Kind::I32, value)
    end

    def self.i64(value : Int64) : Value
      new(Kind::I64, value)
    end

    def self.f32(value : Float32) : Value
      new(Kind::F32, value)
    end

    def self.f64(value : Float64) : Value
      new(Kind::F64, value)
    end

    def self.v128(value : V128) : Value
      new(Kind::V128, value)
    end

    def self.func_ref(index : UInt32?) : Value
      # Use 1-based indexing internally: 0 = null, 1 = index 0, 2 = index 1, etc.
      new(Kind::FuncRef, index.nil? ? 0_u32 : index + 1)
    end

    def self.extern_ref(index : UInt32?) : Value
      # Use 1-based indexing internally: 0 = null, 1 = index 0, 2 = index 1, etc.
      new(Kind::ExternRef, index.nil? ? 0_u32 : index + 1)
    end

    def self.i31_ref(value : Int32?) : Value
      # 0 = null; non-null encodes 31-bit signed int with bit 31 set
      if v = value
        new(Kind::I31Ref, ((v.unsafe_as(UInt32) & 0x7FFF_FFFF_u32) | 0x8000_0000_u32))
      else
        new(Kind::I31Ref, 0_u32)
      end
    end

    def self.struct_ref(addr : UInt32?) : Value
      new(Kind::StructRef, addr.nil? ? 0_u32 : addr + 1)
    end

    def self.array_ref(addr : UInt32?) : Value
      new(Kind::ArrayRef, addr.nil? ? 0_u32 : addr + 1)
    end

    def self.exn_ref(addr : UInt32?) : Value
      new(Kind::ExnRef, addr.nil? ? 0_u32 : addr + 1)
    end

    def self.null_ref : Value
      new(Kind::NullRef, 0_u32)
    end

    # Accessors with type checking
    def as_i32 : Int32
      raise Error::TypeMismatch.new("i32", @kind.to_s) unless @kind.i32?
      @val.as(Int32)
    end

    def as_i64 : Int64
      raise Error::TypeMismatch.new("i64", @kind.to_s) unless @kind.i64?
      @val.as(Int64)
    end

    def as_f32 : Float32
      raise Error::TypeMismatch.new("f32", @kind.to_s) unless @kind.f32?
      @val.as(Float32)
    end

    def as_f64 : Float64
      raise Error::TypeMismatch.new("f64", @kind.to_s) unless @kind.f64?
      @val.as(Float64)
    end

    def as_v128 : V128
      raise Error::TypeMismatch.new("v128", @kind.to_s) unless @kind.v128?
      @val.as(V128)
    end

    def as_func_ref : UInt32?
      raise Error::TypeMismatch.new("funcref", @kind.to_s) unless @kind.func_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    def as_extern_ref : UInt32?
      raise Error::TypeMismatch.new("externref", @kind.to_s) unless @kind.extern_ref? || @kind.null_ref?
      return nil if @kind.null_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    def as_i31_s : Int32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("i31ref", @kind.to_s) unless @kind.i31_ref?
      raw = @val.as(UInt32)
      return nil if raw == 0_u32
      # Sign-extend 31-bit integer to 32-bit signed
      v = raw & 0x7FFF_FFFF_u32
      ((v << 1).unsafe_as(Int32)) >> 1
    end

    def as_i31_u : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("i31ref", @kind.to_s) unless @kind.i31_ref?
      raw = @val.as(UInt32)
      return nil if raw == 0_u32
      raw & 0x7FFF_FFFF_u32
    end

    def as_struct_ref : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("structref", @kind.to_s) unless @kind.struct_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    def as_array_ref : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("arrayref", @kind.to_s) unless @kind.array_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

    def as_exn_ref : UInt32?
      return nil if @kind.null_ref?
      raise Error::TypeMismatch.new("exnref", @kind.to_s) unless @kind.exn_ref?
      ref = @val.as(UInt32)
      ref == 0_u32 ? nil : ref - 1
    end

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

    def ref_eq?(other : Value) : Bool
      return true if is_null_ref? && other.is_null_ref?
      return false if is_null_ref? || other.is_null_ref?
      @kind == other.kind && @val == other.@val
    end

    # Type predicates
    def i32? : Bool
      @kind.i32?
    end

    def i64? : Bool
      @kind.i64?
    end

    def f32? : Bool
      @kind.f32?
    end

    def f64? : Bool
      @kind.f64?
    end

    def v128? : Bool
      @kind.v128?
    end

    def func_ref? : Bool
      @kind.func_ref?
    end

    def extern_ref? : Bool
      @kind.extern_ref?
    end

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
