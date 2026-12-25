module Awsm::Types
  # The canonical types behind a module's type section, together with the
  # matching (subtyping) rules, which depend on them.
  #
  # Each matching method takes the candidate first and the expected type
  # second. Both use this module's type indices unless *expected_types* names
  # the module the second one came from, as when checking an import against
  # another module's export. Both must stem from the same `TypeRegistry`.
  class ResolvedTypes
    include Indexable(CanonicalType)

    # The section these types were resolved from.
    getter section : TypeSection

    @types = [] of CanonicalType

    protected def initialize(@section : TypeSection)
    end

    protected def concat(types : ::Array(CanonicalType)) : Nil
      @types.concat(types)
    end

    # Number of types.
    def size : Int32
      @types.size
    end

    # :nodoc:
    def unsafe_fetch(index : Int) : CanonicalType
      @types.unsafe_fetch(index)
    end

    # Sharedness of *type*.
    def sharedness(type : HeapType) : Sharedness
      type.sharedness || (self[type.type_index.not_nil!].shared? ? Sharedness::Shared : Sharedness::Unshared)
    end

    # Whether something shared may contain *type*. Numbers and vectors always
    # can, references if what they refer to is shared.
    def shareable?(type : ValueType) : Bool
      ref = type.ref_type
      ref.nil? || !sharedness(ref.heap_type).unshared?
    end

    # Whether heap type *type* is a subtype of *expected*.
    def matches?(type : HeapType, expected : HeapType, expected_types : ResolvedTypes = self) : Bool
      return true if type.bottom?
      return false if expected.bottom?
      if index = type.type_index
        canonical = self[index]
        if expected_index = expected.type_index
          canonical.subtype_of?(expected_types[expected_index])
        else
          canonical.subtype_of?(expected.abstract_type.not_nil!) && canonical.shared? == expected.sharedness.try(&.shared?)
        end
      else
        abstract_type = type.abstract_type.not_nil!
        return false unless type.sharedness.not_nil!.matches?(expected_types.sharedness(expected))
        if expected_index = expected.type_index
          abstract_type.bottom? && abstract_type.top == expected_types[expected_index].abstract_type.top
        else
          abstract_type.subtype_of?(expected.abstract_type.not_nil!)
        end
      end
    end

    # Whether reference type *type* is a subtype of *expected*.
    def matches?(type : RefType, expected : RefType, expected_types : ResolvedTypes = self) : Bool
      (expected.nullable? || !type.nullable?) && matches?(type.heap_type, expected.heap_type, expected_types)
    end

    # Whether value type *type* is a subtype of *expected*.
    def matches?(type : ValueType, expected : ValueType, expected_types : ResolvedTypes = self) : Bool
      return true if type.bottom?
      ref = type.ref_type
      expected_ref = expected.ref_type
      return type == expected unless ref && expected_ref
      matches?(ref, expected_ref, expected_types)
    end

    # Whether each type in *types* is a subtype of its counterpart in *expected*.
    def matches?(types : ResultType, expected : ResultType, expected_types : ResolvedTypes = self) : Bool
      types.size == expected.size && types.zip(expected).all? { |a, b| matches?(a, b, expected_types) }
    end

    # Whether storage type *type* is a subtype of *expected*.
    def matches?(type : StorageType, expected : StorageType, expected_types : ResolvedTypes = self) : Bool
      return type == expected unless type.is_a?(ValueType) && expected.is_a?(ValueType)
      matches?(type, expected, expected_types)
    end

    # Whether field type *type* is a subtype of *expected*. Mutable fields are
    # invariant.
    def matches?(type : FieldType, expected : FieldType, expected_types : ResolvedTypes = self) : Bool
      return false unless type.mutable? == expected.mutable?
      return false unless matches?(type.storage_type, expected.storage_type, expected_types)
      !type.mutable? || expected_types.matches?(expected.storage_type, type.storage_type, self)
    end

    # Whether *type* may declare *expected* as its supertype.
    def matches?(type : CompositeType, expected : CompositeType, expected_types : ResolvedTypes = self) : Bool
      case type
      in FuncType
        expected.is_a?(FuncType) &&
          expected_types.matches?(expected.params, type.params, self) &&
          matches?(type.results, expected.results, expected_types)
      in StructType
        expected.is_a?(StructType) && type.fields.size >= expected.fields.size &&
          expected.fields.each_with_index.all? { |field, i| matches?(type.fields[i], field, expected_types) }
      in ArrayType
        expected.is_a?(ArrayType) && matches?(type.element, expected.element, expected_types)
      end
    end

    # Whether an entity with limits *limits* satisfies an import of *expected*.
    def matches?(limits : Limits, expected : Limits, expected_types : ResolvedTypes = self) : Bool
      return false unless limits.memory64? == expected.memory64? && limits.min >= expected.min
      return true unless expected_max = expected.max
      limits.max.try(&.<=(expected_max)) || false
    end

    # Whether a memory of type *type* satisfies an import of *expected*.
    def matches?(type : MemType, expected : MemType, expected_types : ResolvedTypes = self) : Bool
      type.shared? == expected.shared? && matches?(type.limits, expected.limits, expected_types)
    end

    # Whether a table of type *type* satisfies an import of *expected*.
    def matches?(type : TableType, expected : TableType, expected_types : ResolvedTypes = self) : Bool
      type.shared? == expected.shared? && matches?(type.limits, expected.limits, expected_types) &&
        equivalent?(type.elem_type, expected.elem_type, expected_types)
    end

    # Whether a global of type *type* satisfies an import of *expected*.
    def matches?(type : GlobalType, expected : GlobalType, expected_types : ResolvedTypes = self) : Bool
      return false unless type.mutable == expected.mutable && type.shared? == expected.shared? && type.thread_local? == expected.thread_local?
      return equivalent?(type.value_type, expected.value_type, expected_types) if type.mutable
      matches?(type.value_type, expected.value_type, expected_types)
    end

    # Whether a tag of type *type* satisfies an import of *expected*.
    def matches?(type : TagType, expected : TagType, expected_types : ResolvedTypes = self) : Bool
      self[type.type_idx].same?(expected_types[expected.type_idx])
    end

    # Whether both value types are subtypes of each other.
    def equivalent?(type : ValueType, other : ValueType, other_types : ResolvedTypes = self) : Bool
      matches?(type, other, other_types) && other_types.matches?(other, type, self)
    end
  end
end
