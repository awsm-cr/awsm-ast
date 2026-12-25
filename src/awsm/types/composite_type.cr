module Awsm::Types
  # An ordered list of value types: the parameters or results of a function.
  struct ResultType
    include Indexable(ValueType)

    # The value types in order.
    getter types : Array(ValueType)

    # Creates a result type from *types*.
    def initialize(@types = [] of ValueType)
    end

    # The result type with no values.
    def self.empty : ResultType
      new
    end

    # Number of values.
    def size : Int32
      @types.size
    end

    # :nodoc:
    def unsafe_fetch(index : Int) : ValueType
      @types.unsafe_fetch(index)
    end

    def ==(other : ResultType) : Bool
      @types == other.types
    end

    # :nodoc:
    def hash(hasher)
      @types.hash(hasher)
    end

    # Writes the types as `[i32, i64]`.
    def to_s(io : IO) : Nil
      io << '['
      @types.join(io, ", ")
      io << ']'
    end
  end

  # A function signature.
  #
  # ```
  # i32 = Awsm::Types::ValueType::I32
  # Awsm::Types::FuncType.new([i32, i32], [i32]).to_s # => "func [i32, i32] -> [i32]"
  # ```
  struct FuncType
    # Parameter types.
    getter params : ResultType
    # Result types.
    getter results : ResultType

    # Creates a signature.
    def initialize(@params : ResultType, @results : ResultType)
    end

    # Creates a signature from plain arrays.
    def self.new(params : Array(ValueType), results : Array(ValueType))
      new(ResultType.new(params), ResultType.new(results))
    end

    # Writes the signature as `func [params] -> [results]`.
    def to_s(io : IO) : Nil
      io << "func " << @params << " -> " << @results
    end
  end

  # Packed integer types, allowed only as struct and array storage.
  enum PackedType : UInt8
    I8  = 0x78
    I16 = 0x77

    # Text format keyword.
    def to_wat : String
      i8? ? "i8" : "i16"
    end
  end

  # What a struct field or array element holds.
  alias StorageType = ValueType | PackedType

  # A struct field or array element: its storage type and mutability.
  struct FieldType
    # The type as stored.
    getter storage_type : StorageType
    # Whether it can be written after allocation.
    getter? mutable : Bool

    # Creates a field type.
    def initialize(@storage_type : StorageType, @mutable : Bool = false)
    end

    # Whether the field is stored as `i8` or `i16`.
    def packed? : Bool
      @storage_type.is_a?(PackedType)
    end

    # The type of the field on the operand stack; packed fields become `i32`.
    def unpacked : ValueType
      case type = @storage_type
      in ValueType  then type
      in PackedType then ValueType::I32
      end
    end

    # Writes the text format form, for example `(mut i8)`.
    def to_s(io : IO) : Nil
      name = (type = @storage_type).is_a?(PackedType) ? type.to_wat : type
      mutable? ? io << "(mut " << name << ')' : io << name
    end
  end

  # A struct type.
  struct StructType
    # The fields in order.
    getter fields : Array(FieldType)

    # Creates a struct type.
    def initialize(@fields : Array(FieldType) = [] of FieldType)
    end

    # Writes the type as `struct [i32, (mut i8)]`.
    def to_s(io : IO) : Nil
      io << "struct ["
      @fields.join(io, ", ")
      io << ']'
    end
  end

  # An array type.
  struct ArrayType
    # The type of every element.
    getter element : FieldType

    # Creates an array type.
    def initialize(@element : FieldType)
    end

    # Writes the type as `array (mut i8)`.
    def to_s(io : IO) : Nil
      io << "array " << @element
    end
  end

  # The structural part of a type definition.
  alias CompositeType = FuncType | StructType | ArrayType

  # A type definition: a composite type, whether it may be extended, and the
  # type section indices of its declared supertypes. WebAssembly 3.0 allows at
  # most one supertype; the binary and text formats can express more, which
  # validation rejects.
  struct SubType
    # Whether no other type may declare this one as its supertype.
    getter? final : Bool
    # Type section indices of the declared supertypes.
    getter super_types : Array(UInt32)
    # The type itself.
    getter composite : CompositeType
    # Whether several threads may use functions or objects of the type, as in the
    # shared-everything-threads proposal.
    getter? shared : Bool

    # Creates a type definition.
    def initialize(@composite : CompositeType, @final : Bool = true, @super_types : Array(UInt32) = [] of UInt32, @shared : Bool = false)
    end

    # The composite type if it is a function type.
    def func_type? : FuncType?
      @composite.as?(FuncType)
    end

    # The composite type if it is a struct type.
    def struct_type? : StructType?
      @composite.as?(StructType)
    end

    # The composite type if it is an array type.
    def array_type? : ArrayType?
      @composite.as?(ArrayType)
    end

    # Writes the composite type, preceded by `shared` if it is, and by `sub` or
    # `sub final` and the supertypes unless it is final and has none.
    def to_s(io : IO) : Nil
      unless final? && @super_types.empty?
        io << "sub "
        io << "final " if final?
        @super_types.each { |index| io << index << ' ' }
      end
      io << "shared " if shared?
      io << @composite
    end
  end
end
