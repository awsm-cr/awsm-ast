module Awsm::Types
  # WebAssembly 3.0 Heap Types (Typed Function References, WasmGC, Exception Handling)
  enum AbstractHeapType : UInt8
    NoFunc   = 0x73
    NoExtern = 0x72
    None     = 0x71
    Func     = 0x70
    Extern   = 0x6F
    Any      = 0x6E
    Eq       = 0x6D
    I31      = 0x6C
    Struct   = 0x6B
    Array    = 0x6A
    Exn      = 0x69
    NoExn    = 0x74

    def to_wat : String
      case self
      when .no_func?   then "nofunc"
      when .no_extern? then "noextern"
      when .none?      then "none"
      when .func?      then "func"
      when .extern?    then "extern"
      when .any?       then "any"
      when .eq?        then "eq"
      when .i31?       then "i31"
      when .struct?    then "struct"
      when .array?     then "array"
      when .exn?       then "exn"
      when .no_exn?    then "noexn"
      else                  "unknown"
      end
    end

    def self.from_wat(name : String) : AbstractHeapType?
      case name
      when "nofunc", "nullfuncref"     then NoFunc
      when "noextern", "nullexternref" then NoExtern
      when "none", "nullref"           then None
      when "func", "funcref"           then Func
      when "extern", "externref"       then Extern
      when "any", "anyref"             then Any
      when "eq", "eqref"               then Eq
      when "i31", "i31ref"             then I31
      when "struct", "structref"       then Struct
      when "array", "arrayref"         then Array
      when "exn", "exnref"             then Exn
      when "noexn", "nullexnref"       then NoExn
      else                                  nil
      end
    end
  end

  # Reference heap type: either an abstract heap type or a concrete type index
  struct HeapType
    getter abstract_type : AbstractHeapType?
    getter type_index : UInt32?

    def self.abstract(t : AbstractHeapType) : HeapType
      new(abstract_type: t, type_index: nil)
    end

    def self.concrete(idx : UInt32) : HeapType
      new(abstract_type: nil, type_index: idx)
    end

    private def initialize(@abstract_type : AbstractHeapType?, @type_index : UInt32?)
    end

    def abstract? : Bool
      !@abstract_type.nil?
    end

    def concrete? : Bool
      !@type_index.nil?
    end

    def ==(other : HeapType) : Bool
      @abstract_type == other.abstract_type && @type_index == other.type_index
    end

    def to_s(io : IO) : Nil
      if at = @abstract_type
        io << at.to_wat
      elsif idx = @type_index
        io << idx
      end
    end
  end

  # Concrete/abstract reference type with nullability: (ref null? heaptype)
  struct RefType
    getter heap_type : HeapType
    getter? nullable : Bool

    def initialize(@heap_type : HeapType, @nullable : Bool = true)
    end

    def self.from_value_type(vt : ValueType) : RefType
      case vt
      when .func_ref?        then new(HeapType.abstract(AbstractHeapType::Func), true)
      when .extern_ref?      then new(HeapType.abstract(AbstractHeapType::Extern), true)
      when .any_ref?         then new(HeapType.abstract(AbstractHeapType::Any), true)
      when .eq_ref?          then new(HeapType.abstract(AbstractHeapType::Eq), true)
      when .i31_ref?         then new(HeapType.abstract(AbstractHeapType::I31), true)
      when .struct_ref?      then new(HeapType.abstract(AbstractHeapType::Struct), true)
      when .array_ref?       then new(HeapType.abstract(AbstractHeapType::Array), true)
      when .exn_ref?         then new(HeapType.abstract(AbstractHeapType::Exn), true)
      when .null_ref?        then new(HeapType.abstract(AbstractHeapType::None), true)
      when .null_extern_ref? then new(HeapType.abstract(AbstractHeapType::NoExtern), true)
      when .null_func_ref?   then new(HeapType.abstract(AbstractHeapType::NoFunc), true)
      when .null_exn_ref?    then new(HeapType.abstract(AbstractHeapType::NoExn), true)
      else
        raise Error::ValidationError.new("Not a reference type: #{vt}")
      end
    end

    def to_value_type : ValueType
      if at = @heap_type.abstract_type
        case at
        when .func?      then ValueType::FuncRef
        when .extern?    then ValueType::ExternRef
        when .any?       then ValueType::AnyRef
        when .eq?        then ValueType::EqRef
        when .i31?       then ValueType::I31Ref
        when .struct?    then ValueType::StructRef
        when .array?     then ValueType::ArrayRef
        when .exn?       then ValueType::ExnRef
        when .none?      then ValueType::NullRef
        when .no_extern? then ValueType::NullExternRef
        when .no_func?   then ValueType::NullFuncRef
        when .no_exn?    then ValueType::NullExnRef
        else                  ValueType::AnyRef
        end
      else
        @nullable ? ValueType::TypedRefNull : ValueType::TypedRef
      end
    end

    def ==(other : RefType) : Bool
      @heap_type == other.heap_type && @nullable == other.nullable?
    end

    def to_s(io : IO) : Nil
      io << "(ref "
      io << "null " if @nullable
      @heap_type.to_s(io)
      io << ")"
    end
  end

  # Packed storage types for WasmGC struct/array fields
  enum PackedType : UInt8
    I8  = 0x78
    I16 = 0x77

    def to_s(io : IO) : Nil
      io << (i8? ? "i8" : "i16")
    end
  end

  # Storage type for a GC struct field or array element
  alias StorageType = ValueType | PackedType | RefType

  # GC field type (storage type + mutability)
  struct FieldType
    getter storage_type : StorageType
    getter? mutable : Bool

    def initialize(@storage_type : StorageType, @mutable : Bool = false)
    end

    def ==(other : FieldType) : Bool
      @storage_type == other.storage_type && @mutable == other.mutable?
    end
  end

  # GC struct type (0x5F)
  struct StructType
    getter fields : Array(FieldType)

    def initialize(@fields : Array(FieldType) = [] of FieldType)
    end

    def ==(other : StructType) : Bool
      @fields == other.fields
    end
  end

  # GC array type (0x5E)
  struct ArrayType
    getter element : FieldType

    def initialize(@element : FieldType)
    end

    def ==(other : ArrayType) : Bool
      @element == other.element
    end
  end

  # Composite type: func, struct, or array
  alias CompositeType = FuncType | StructType | ArrayType

  # Subtype definition (supports sub / sub final inheritance in WasmGC)
  struct SubType
    getter? is_final : Bool
    getter super_types : Array(UInt32)
    getter composite : CompositeType

    def initialize(@composite : CompositeType, @is_final : Bool = true, @super_types : Array(UInt32) = [] of UInt32)
    end

    def func_type? : FuncType?
      @composite.as?(FuncType)
    end

    def struct_type? : StructType?
      @composite.as?(StructType)
    end

    def array_type? : ArrayType?
      @composite.as?(ArrayType)
    end

    def ==(other : SubType) : Bool
      @is_final == other.is_final? && @super_types == other.super_types && @composite == other.composite
    end
  end

  # Exception tag type (Wasm 3.0 Exception Handling)
  struct TagType
    getter attribute : UInt8
    getter type_idx : UInt32

    def initialize(@type_idx : UInt32, @attribute : UInt8 = 0_u8)
    end

    def ==(other : TagType) : Bool
      @attribute == other.attribute && @type_idx == other.type_idx
    end
  end
end
