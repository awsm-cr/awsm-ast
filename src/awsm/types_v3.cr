# WebAssembly 3.0 type system extensions, including typed function references,
# WasmGC structs/arrays/subtyping, and exception handling tag types.
#
# ```
# heap = Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::Any)
# ref_type = Awsm::Types::RefType.new(heap, nullable: true)
# ref_type.to_s # => "(ref null any)"
# ```
module Awsm::Types
  # WebAssembly 3.0 abstract heap types used by Typed Function References,
  # WasmGC, and Exception Handling.
  #
  # ```
  # ht = Awsm::Types::AbstractHeapType.from_wat("struct")
  # ht.try(&.to_wat) # => "struct"
  # ```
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

    # Returns the WebAssembly Text (WAT) keyword for this abstract heap type.
    #
    # - Returns: WAT keyword string (for example, `"func"`, `"any"`, or `"struct"`).
    #
    # ```
    # Awsm::Types::AbstractHeapType::Func.to_wat # => "func"
    # ```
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

    # Parses an `AbstractHeapType` from a WAT heap type or shorthand reference
    # type name (such as `"func"` or `"funcref"`).
    #
    # - *name*: WAT heap type or reference type keyword.
    # - Returns: The matching `AbstractHeapType`, or `nil` if *name* is unrecognized.
    #
    # ```
    # Awsm::Types::AbstractHeapType.from_wat("funcref") # => AbstractHeapType::Func
    # Awsm::Types::AbstractHeapType.from_wat("invalid") # => nil
    # ```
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

  # A reference heap type, representing either an `AbstractHeapType` or a
  # concrete module type index.
  #
  # ```
  # abs = Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::Func)
  # conc = Awsm::Types::HeapType.concrete(0_u32)
  # abs.abstract?  # => true
  # conc.concrete? # => true
  # ```
  struct HeapType
    getter abstract_type : AbstractHeapType?
    getter type_index : UInt32?

    # Creates a `HeapType` wrapping an `AbstractHeapType`.
    #
    # - *t*: The abstract heap type.
    # - Returns: A new abstract `HeapType`.
    #
    # ```
    # Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::Eq)
    # ```
    def self.abstract(t : AbstractHeapType) : HeapType
      new(abstract_type: t, type_index: nil)
    end

    # Creates a `HeapType` referring to a concrete type index in the module's
    # type section.
    #
    # - *idx*: Zero-based type section index.
    # - Returns: A new concrete `HeapType`.
    #
    # ```
    # Awsm::Types::HeapType.concrete(2_u32)
    # ```
    def self.concrete(idx : UInt32) : HeapType
      new(abstract_type: nil, type_index: idx)
    end

    private def initialize(@abstract_type : AbstractHeapType?, @type_index : UInt32?)
    end

    # Returns `true` if this heap type is an abstract heap type.
    #
    # - Returns: `true` when `abstract_type` is present, `false` otherwise.
    def abstract? : Bool
      !@abstract_type.nil?
    end

    # Returns `true` if this heap type references a concrete type index.
    #
    # - Returns: `true` when `type_index` is present, `false` otherwise.
    def concrete? : Bool
      !@type_index.nil?
    end

    # Returns `true` if *other* represents the same abstract heap type or
    # concrete type index.
    #
    # - *other*: Another `HeapType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : HeapType) : Bool
      @abstract_type == other.abstract_type && @type_index == other.type_index
    end

    # Writes the WAT representation of this heap type (its keyword or numeric
    # type index) to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      if at = @abstract_type
        io << at.to_wat
      elsif idx = @type_index
        io << idx
      end
    end
  end

  # Concrete or abstract reference type with nullability, corresponding to
  # `(ref null? heaptype)` in WebAssembly 3.0.
  #
  # ```
  # ref = Awsm::Types::RefType.from_value_type(Awsm::Types::ValueType::FuncRef)
  # ref.to_s # => "(ref null func)"
  # ```
  struct RefType
    getter heap_type : HeapType
    getter? nullable : Bool

    # Creates a new `RefType`.
    #
    # - *heap_type*: Underlying abstract or concrete `HeapType`.
    # - *nullable*: Whether `null` is a valid inhabitant of this reference type (defaults to `true`).
    def initialize(@heap_type : HeapType, @nullable : Bool = true)
    end

    # Converts a reference `ValueType` into its equivalent nullable `RefType`.
    #
    # Raises `Error::ValidationError` if *vt* is not a reference type.
    #
    # - *vt*: Reference `ValueType` to convert.
    # - Returns: The corresponding nullable `RefType`.
    #
    # ```
    # Awsm::Types::RefType.from_value_type(Awsm::Types::ValueType::ExternRef)
    # ```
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

    # Converts this `RefType` back into a `ValueType`.
    #
    # Abstract heap types map to their corresponding abstract reference
    # `ValueType`; concrete heap types map to `ValueType::TypedRefNull` or
    # `ValueType::TypedRef` depending on `nullable?`.
    #
    # - Returns: The corresponding `ValueType`.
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

    # Returns `true` if *other* has the same heap type and nullability.
    #
    # - *other*: Another `RefType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : RefType) : Bool
      @heap_type == other.heap_type && @nullable == other.nullable?
    end

    # Writes the WAT representation `(ref heaptype)` or `(ref null heaptype)`
    # to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "(ref "
      io << "null " if @nullable
      @heap_type.to_s(io)
      io << ")"
    end
  end

  # Packed integer storage types (`i8` and `i16`) permitted in WasmGC struct
  # fields and array elements.
  #
  # ```
  # packed = Awsm::Types::PackedType::I8
  # packed.to_s # => "i8"
  # ```
  enum PackedType : UInt8
    I8  = 0x78
    I16 = 0x77

    # Writes the WAT name (`"i8"` or `"i16"`) of this packed type to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << (i8? ? "i8" : "i16")
    end
  end

  # Storage type for a GC struct field or array element
  alias StorageType = ValueType | PackedType | RefType

  # WasmGC field descriptor combining a `StorageType` with mutability.
  #
  # ```
  # field = Awsm::Types::FieldType.new(Awsm::Types::ValueType::I32, mutable: true)
  # field.mutable? # => true
  # ```
  struct FieldType
    getter storage_type : StorageType
    getter? mutable : Bool

    # Creates a new `FieldType`.
    #
    # - *storage_type*: Storage type of the field (`ValueType`, `PackedType`, or `RefType`).
    # - *mutable*: Whether the field can be mutated after allocation (defaults to `false`).
    def initialize(@storage_type : StorageType, @mutable : Bool = false)
    end

    # Returns `true` if *other* has the same storage type and mutability.
    #
    # - *other*: Another `FieldType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : FieldType) : Bool
      @storage_type == other.storage_type && @mutable == other.mutable?
    end
  end

  # WasmGC struct composite type (`0x5F`), consisting of an ordered list of
  # `FieldType`s.
  #
  # ```
  # point = Awsm::Types::StructType.new([
  #   Awsm::Types::FieldType.new(Awsm::Types::ValueType::F64),
  #   Awsm::Types::FieldType.new(Awsm::Types::ValueType::F64),
  # ])
  # point.fields.size # => 2
  # ```
  struct StructType
    getter fields : Array(FieldType)

    # Creates a new `StructType` with the given *fields*.
    #
    # - *fields*: Ordered list of struct field descriptors (defaults to empty).
    def initialize(@fields : Array(FieldType) = [] of FieldType)
    end

    # Returns `true` if *other* has identical fields in the same order.
    #
    # - *other*: Another `StructType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : StructType) : Bool
      @fields == other.fields
    end
  end

  # WasmGC array composite type (`0x5E`), describing a homogeneous GC-managed
  # array of elements with a single `FieldType`.
  #
  # ```
  # byte_array = Awsm::Types::ArrayType.new(
  #   Awsm::Types::FieldType.new(Awsm::Types::PackedType::I8, mutable: true)
  # )
  # byte_array.element.mutable? # => true
  # ```
  struct ArrayType
    getter element : FieldType

    # Creates a new `ArrayType` with the given *element* field descriptor.
    #
    # - *element*: `FieldType` describing the storage type and mutability of each element.
    def initialize(@element : FieldType)
    end

    # Returns `true` if *other* has the same element `FieldType`.
    #
    # - *other*: Another `ArrayType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : ArrayType) : Bool
      @element == other.element
    end
  end

  # Composite type: func, struct, or array
  alias CompositeType = FuncType | StructType | ArrayType

  # WasmGC subtype definition wrapping a `CompositeType` with finality and
  # optional declared supertype indices (`sub` / `sub final`).
  #
  # ```
  # func_type = Awsm::Types::FuncType.new([] of Awsm::Types::ValueType, [Awsm::Types::ValueType::I32])
  # sub = Awsm::Types::SubType.new(func_type, is_final: true)
  # sub.func_type? # => func_type
  # ```
  struct SubType
    getter? is_final : Bool
    getter super_types : Array(UInt32)
    getter composite : CompositeType

    # Creates a new `SubType`.
    #
    # - *composite*: Underlying `FuncType`, `StructType`, or `ArrayType`.
    # - *is_final*: Whether this type cannot be further subtyped (defaults to `true`).
    # - *super_types*: Type indices of declared supertypes (defaults to empty).
    def initialize(@composite : CompositeType, @is_final : Bool = true, @super_types : Array(UInt32) = [] of UInt32)
    end

    # Returns the underlying `FuncType` if this subtype wraps a function type,
    # or `nil` otherwise.
    #
    # - Returns: `FuncType` or `nil`.
    def func_type? : FuncType?
      @composite.as?(FuncType)
    end

    # Returns the underlying `StructType` if this subtype wraps a struct type,
    # or `nil` otherwise.
    #
    # - Returns: `StructType` or `nil`.
    def struct_type? : StructType?
      @composite.as?(StructType)
    end

    # Returns the underlying `ArrayType` if this subtype wraps an array type,
    # or `nil` otherwise.
    #
    # - Returns: `ArrayType` or `nil`.
    def array_type? : ArrayType?
      @composite.as?(ArrayType)
    end

    # Returns `true` if *other* has the same finality, supertypes, and
    # composite type.
    #
    # - *other*: Another `SubType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : SubType) : Bool
      @is_final == other.is_final? && @super_types == other.super_types && @composite == other.composite
    end
  end

  # Exception tag type descriptor (WebAssembly 3.0 Exception Handling).
  #
  # Associates a tag attribute byte (currently `0x00` for exceptions) with a
  # function type index describing the tag's payload parameter types.
  #
  # ```
  # tag = Awsm::Types::TagType.new(type_idx: 0_u32)
  # tag.type_idx # => 0_u32
  # ```
  struct TagType
    getter attribute : UInt8
    getter type_idx : UInt32

    # Creates a new `TagType`.
    #
    # - *type_idx*: Index of the function type defining the tag's parameters.
    # - *attribute*: Tag attribute byte (defaults to `0_u8` for exception tags).
    def initialize(@type_idx : UInt32, @attribute : UInt8 = 0_u8)
    end

    # Returns `true` if *other* has the same attribute byte and type index.
    #
    # - *other*: Another `TagType` to compare against.
    # - Returns: `true` if equal, `false` otherwise.
    def ==(other : TagType) : Bool
      @attribute == other.attribute && @type_idx == other.type_idx
    end
  end
end
