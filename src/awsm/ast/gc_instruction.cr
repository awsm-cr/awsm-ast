module Awsm::AST
  # An instruction without immediates: `array.len`, `ref.i31`, `i31.get_s`,
  # `i31.get_u`, `any.convert_extern` or `extern.convert_any`.
  class GcSimpleInstruction < Instruction
    # The operation.
    getter gc_opcode : GcOpcode

    # Creates the instruction.
    def initialize(@gc_opcode : GcOpcode)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @gc_opcode.to_name
    end
  end

  # A struct or array instruction whose only immediate is a type index.
  class GcTypeInstruction < Instruction
    # The operation.
    getter gc_opcode : GcOpcode
    # Struct or array type.
    getter type_idx : UInt32

    # Creates the instruction.
    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @gc_opcode.to_name
    end
  end

  # `struct.get`, `struct.get_s`, `struct.get_u` or `struct.set`.
  class GcStructFieldInstruction < Instruction
    # The operation.
    getter gc_opcode : GcOpcode
    # Struct type.
    getter type_idx : UInt32
    # Field to access.
    getter field_idx : UInt32

    # Creates the instruction.
    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32, @field_idx : UInt32)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @gc_opcode.to_name
    end
  end

  # `array.new_fixed`.
  class GcArrayNewFixedInstruction < Instruction
    # Array type.
    getter type_idx : UInt32
    # Number of elements taken from the stack.
    getter count : UInt32

    # Creates the instruction.
    def initialize(@type_idx : UInt32, @count : UInt32)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      GcOpcode::ArrayNewFixed.to_name
    end
  end

  # `array.new_data`, `array.new_elem`, `array.init_data` or `array.init_elem`.
  class GcArraySegInstruction < Instruction
    # The operation.
    getter gc_opcode : GcOpcode
    # Array type.
    getter type_idx : UInt32
    # Data or element segment to read.
    getter seg_idx : UInt32

    # Creates the instruction.
    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32, @seg_idx : UInt32)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @gc_opcode.to_name
    end
  end

  # `array.copy`.
  class GcArrayCopyInstruction < Instruction
    # Destination array type.
    getter dst_type_idx : UInt32
    # Source array type.
    getter src_type_idx : UInt32

    # Creates the instruction.
    def initialize(@dst_type_idx : UInt32, @src_type_idx : UInt32)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      GcOpcode::ArrayCopy.to_name
    end
  end

  # `ref.test` or `ref.cast`.
  class GcRefCastInstruction < Instruction
    # The operation.
    getter gc_opcode : GcOpcode
    # Heap type to test for.
    getter heap_type : Types::HeapType

    # Creates the instruction.
    def initialize(@gc_opcode : GcOpcode, @heap_type : Types::HeapType)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @gc_opcode.to_name
    end

    # Whether null passes the test.
    def nullable? : Bool
      @gc_opcode.ref_test_null? || @gc_opcode.ref_cast_null?
    end

    # The complete type to test for.
    def ref_type : Types::RefType
      Types::RefType.new(@heap_type, nullable?)
    end
  end

  # `br_on_cast` or `br_on_cast_fail`.
  class GcBrOnCastInstruction < Instruction
    # The operation.
    getter gc_opcode : GcOpcode
    # Branch target.
    getter label_idx : UInt32
    # Static type of the operand.
    getter source_type : Types::RefType
    # Type to test for.
    getter target_type : Types::RefType

    # Creates the instruction.
    def initialize(@gc_opcode : GcOpcode, @label_idx : UInt32, @source_type : Types::RefType, @target_type : Types::RefType)
      super(Opcode::GcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @gc_opcode.to_name
    end
  end
end
