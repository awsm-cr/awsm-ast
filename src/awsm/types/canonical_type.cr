# The types of WebAssembly 3.0. See `Types::ValueType`.
module Awsm::Types
  # A type definition reduced to its identity. Structurally equal definitions
  # from any module resolved through the same `TypeRegistry` share one
  # instance, so `same?` or a comparison of `#id` decides type equality.
  class CanonicalType
    # Shape of the underlying composite type.
    enum Kind : UInt8
      Function
      Struct
      Array
    end

    # Number unique within the registry.
    getter id : UInt32
    # Whether this is a function, struct or array type.
    getter kind : Kind
    # Whether this is a shared type.
    getter? shared : Bool
    # Every type this one is a subtype of, from the root of its hierarchy down
    # to this type itself. The position of a type in its own list is its
    # depth, so a subtype test is a single lookup.
    getter supertypes : ::Array(CanonicalType)

    protected def initialize(@id : UInt32, @kind : Kind, @shared : Bool, parent : CanonicalType?)
      @supertypes = parent ? parent.supertypes.dup : [] of CanonicalType
      @supertypes << self
    end

    # Number of proper supertypes.
    def depth : Int32
      @supertypes.size - 1
    end

    # Whether values of this type also belong to *other*.
    def subtype_of?(other : CanonicalType) : Bool
      other.same?(@supertypes[other.depth]?)
    end

    # The abstract heap type directly above this kind of type.
    def abstract_type : AbstractHeapType
      case @kind
      in Kind::Function then AbstractHeapType::Func
      in Kind::Struct   then AbstractHeapType::Struct
      in Kind::Array    then AbstractHeapType::Array
      end
    end

    # Whether values of this type also belong to the abstract type *other*.
    def subtype_of?(other : AbstractHeapType) : Bool
      abstract_type.subtype_of?(other)
    end
  end
end
