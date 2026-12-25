module Awsm::Types
  # The type definitions of a module, in index order and partitioned into
  # recursion groups.
  #
  # ```
  # types = Awsm::Types::TypeSection.new
  # types << Awsm::Types::FuncType.new([] of Awsm::Types::ValueType, [Awsm::Types::ValueType::I32])
  # types.func_type(0_u32).results.size # => 1
  # ```
  class TypeSection
    include Indexable(SubType)

    @types = [] of SubType
    @groups = [] of Range(Int32, Int32)
    @plain_functions = {} of FuncType => UInt32

    # Number of type definitions.
    def size : Int32
      @types.size
    end

    # :nodoc:
    def unsafe_fetch(index : Int) : SubType
      @types.unsafe_fetch(index)
    end

    # Appends *type* as a recursion group of its own.
    def <<(type : SubType) : self
      add_group([type])
    end

    # Appends a final type without supertypes as a recursion group of its own.
    def <<(type : CompositeType) : self
      self << SubType.new(type)
    end

    # Appends *types* as one recursion group. The group may be empty.
    def add_group(types : Array(SubType)) : self
      first = @types.size
      @types.concat(types)
      @groups << (first...@types.size)
      if types.size == 1 && (type = types[0]).final? && !type.shared? && type.super_types.empty? && (func = type.func_type?)
        @plain_functions.put_if_absent(func, first.to_u32)
      end
      self
    end

    # Removes every definition.
    def clear : self
      @types.clear
      @groups.clear
      @plain_functions.clear
      self
    end

    # The index range of every recursion group, in order.
    def groups : Array(Range(Int32, Int32))
      @groups.dup
    end

    # Index of the first type that is exactly *type*: final, not shared,
    # without supertypes, and alone in its recursion group. The text format resolves
    # inline signatures this way.
    def index_of(type : FuncType) : UInt32?
      @plain_functions[type]?
    end

    # Like `#index_of`, but appends *type* if it is missing.
    def intern(type : FuncType) : UInt32
      index_of(type) || begin
        self << type
        (size - 1).to_u32
      end
    end

    # The function type at *index*. Raises `Error::InvalidTypeIndex` if there
    # is none, or `Error::ValidationError` if the type is not a function.
    def func_type(index : UInt32) : FuncType
      fetch_type(index).func_type? || raise Error::ValidationError.new("Type #{index} is not a function type")
    end

    # The struct type at *index*. Raises like `#func_type`.
    def struct_type(index : UInt32) : StructType
      fetch_type(index).struct_type? || raise Error::ValidationError.new("Type #{index} is not a struct type")
    end

    # The array type at *index*. Raises like `#func_type`.
    def array_type(index : UInt32) : ArrayType
      fetch_type(index).array_type? || raise Error::ValidationError.new("Type #{index} is not an array type")
    end

    private def fetch_type(index : UInt32) : SubType
      self[index]? || raise Error::InvalidTypeIndex.new(index)
    end
  end
end
