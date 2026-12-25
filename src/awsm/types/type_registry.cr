require "sync/rw_lock"
require "./type_section"

module Awsm::Types
  # Assigns canonical types to the type sections of any number of modules.
  #
  # WebAssembly types are iso-recursive: two definitions are the same type if
  # they sit at the same position of structurally equal recursion groups. The
  # registry interns recursion groups, so modules that must agree on types,
  # such as those linked in one store, have to share a registry.
  #
  # ```
  # registry = Awsm::Types::TypeRegistry.new
  # types = Awsm::Types::TypeSection.new
  # types << Awsm::Types::FuncType.new([] of Awsm::Types::ValueType, [] of Awsm::Types::ValueType)
  # registry.resolve(types)[0].same?(registry.resolve(types)[0]) # => true
  # ```
  #
  # A registry can be shared between fibers and threads.
  class TypeRegistry
    # Longest allowed chain of proper supertypes, the limit all major engines
    # share. It bounds the memory a chain of definitions can take up.
    MAX_SUBTYPE_DEPTH = 63

    @lock = Sync::RWLock.new
    @groups = {} of ::Array(Int64) => ::Array(CanonicalType)
    @next_id = 0_u32

    # Checks the definitions in *section* and maps each to its canonical type.
    # Raises an `Error::ValidationError` if a definition refers to an unknown
    # type or does not match its declared supertype.
    def resolve(section : TypeSection) : ResolvedTypes
      resolved = ResolvedTypes.new(section)
      section.groups.each do |group|
        check_references(section, group)
        key = group_key(section, group, resolved)
        types = @lock.read { @groups[key]? }
        types ? resolved.concat(types) : define(section, group, key, resolved)
      end
      resolved
    end

    # Number of distinct types defined so far.
    def size : Int32
      @lock.read { @next_id.to_i32 }
    end

    private def define(section, group, key, resolved) : Nil
      @lock.write do
        if types = @groups[key]?
          return resolved.concat(types)
        end
        types = ::Array(CanonicalType).new(group.size)
        group.each { |index| types << build(section[index], group.begin, types, resolved) }
        resolved.concat(types)
        group.each { |index| check_supertype(section, index, resolved) }
        @next_id += types.size
        @groups[key] = types
      end
    end

    private def build(type : SubType, first : Int32, group : ::Array(CanonicalType), resolved) : CanonicalType
      parent = type.super_types.first?.try do |index|
        index < first ? resolved[index] : group[index - first]
      end
      if parent && parent.depth >= MAX_SUBTYPE_DEPTH
        raise Error::ValidationError.new("Subtype hierarchy is deeper than #{MAX_SUBTYPE_DEPTH}")
      end
      kind = case type.composite
             in FuncType   then CanonicalType::Kind::Function
             in StructType then CanonicalType::Kind::Struct
             in ArrayType  then CanonicalType::Kind::Array
             end
      CanonicalType.new(@next_id + group.size, kind, type.shared?, parent)
    end

    private def check_supertype(section, index, resolved) : Nil
      type = section[index]
      return unless super_index = type.super_types.first?
      parent = section[super_index]
      if parent.final?
        raise Error::ValidationError.new("Type #{index} extends final type #{super_index}")
      end
      unless type.shared? == parent.shared? && resolved.matches?(type.composite, parent.composite)
        raise Error::ValidationError.new("Type #{index} does not match its supertype #{super_index}")
      end
    end

    # Rejects references past the end of the group and supertypes that are not
    # defined earlier, so everything after this can index without checks.
    private def check_references(section, group) : Nil
      group.each do |index|
        type = section[index]
        if type.super_types.size > 1
          raise Error::ValidationError.new("Type #{index} has more than one supertype")
        end
        type.super_types.each do |super_index|
          raise Error::UnknownType.new(super_index) if super_index >= index
        end
        each_value_type(type.composite) do |value_type|
          type_index = value_type.ref_type.try(&.heap_type.type_index) || next
          raise Error::UnknownType.new(type_index) if type_index >= group.end
        end
        check_contents(section, index) if type.shared?
      end
    end

    # Requires everything in a shared type to be shared.
    private def check_contents(section, index) : Nil
      each_value_type(section[index].composite) do |value_type|
        next unless heap_type = value_type.ref_type.try(&.heap_type)
        shared = heap_type.type_index.try { |type_index| section[type_index].shared? } || heap_type.sharedness.try(&.shared?)
        raise Error::ValidationError.new("Shared type #{index} must contain shared types only") unless shared
      end
    end

    private def each_value_type(type : CompositeType, &) : Nil
      case type
      in FuncType
        type.params.each { |param| yield param }
        type.results.each { |result| yield result }
      in StructType
        type.fields.each { |field| field.storage_type.as?(ValueType).try { |t| yield t } }
      in ArrayType
        type.element.storage_type.as?(ValueType).try { |t| yield t }
      end
    end

    # Serializes a recursion group so that equal keys mean equal types:
    # references inside the group are relative to its start, all others are
    # canonical identifiers. List lengths make the encoding unambiguous.
    private def group_key(section, group, resolved) : ::Array(Int64)
      Work.spend(group.size)
      key = [group.size.to_i64]
      group.each do |index|
        type = section[index]
        key << (type.final? ? 1_i64 : 0_i64) + (type.shared? ? 2_i64 : 0_i64)
        key << type.super_types.size.to_i64
        type.super_types.each { |super_index| append_index(key, super_index, group, resolved) }
        append_composite(key, type.composite, group, resolved)
      end
      key
    end

    private def append_composite(key, type : CompositeType, group, resolved) : Nil
      case type
      in FuncType
        key << 0_i64 << type.params.size.to_i64
        type.params.each { |param| append_value_type(key, param, group, resolved) }
        key << type.results.size.to_i64
        type.results.each { |result| append_value_type(key, result, group, resolved) }
      in StructType
        key << 1_i64 << type.fields.size.to_i64
        type.fields.each { |field| append_field(key, field, group, resolved) }
      in ArrayType
        key << 2_i64
        append_field(key, type.element, group, resolved)
      end
    end

    private def append_field(key, field : FieldType, group, resolved) : Nil
      key << (field.mutable? ? 1_i64 : 0_i64)
      case type = field.storage_type
      in PackedType then key << type.value.to_i64
      in ValueType  then append_value_type(key, type, group, resolved)
      end
    end

    private def append_value_type(key, type : ValueType, group, resolved) : Nil
      unless ref = type.ref_type
        key << type.to_byte.to_i64
        return
      end
      key << (ref.nullable? ? 0x63_i64 : 0x64_i64)
      if index = ref.heap_type.type_index
        append_index(key, index, group, resolved)
      else
        key << 0_i64 << ref.heap_type.code
      end
    end

    private def append_index(key, index : UInt32, group, resolved) : Nil
      if index >= group.begin
        key << 1_i64 << (index - group.begin).to_i64
      else
        key << 2_i64 << resolved[index].id.to_i64
      end
    end
  end
end
