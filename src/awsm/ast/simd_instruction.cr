module Awsm::AST
  # A vector instruction without immediates.
  class SimdInstruction < Instruction
    # The operation.
    getter simd_opcode : SimdOpcode

    # Creates the instruction.
    def initialize(@simd_opcode : SimdOpcode)
      super(Opcode::SimdPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @simd_opcode.to_name
    end
  end

  # `v128.const`.
  class SimdConstInstruction < Instruction
    # The constant, least significant byte first.
    getter bytes : StaticArray(UInt8, 16)

    # Creates the instruction.
    def initialize(@bytes : StaticArray(UInt8, 16))
      super(Opcode::SimdPrefix)
    end

    # Text format name of the instruction.
    def name : String
      SimdOpcode::V128Const.to_name
    end
  end

  # `i8x16.shuffle`.
  class SimdShuffleInstruction < Instruction
    # Source lane of each result lane; 16 and up select the second operand.
    getter lanes : StaticArray(UInt8, 16)

    # Creates the instruction.
    def initialize(@lanes : StaticArray(UInt8, 16))
      super(Opcode::SimdPrefix)
    end

    # Text format name of the instruction.
    def name : String
      SimdOpcode::I8x16Shuffle.to_name
    end
  end

  # A lane extraction or replacement.
  class SimdLaneInstruction < Instruction
    # The operation.
    getter simd_opcode : SimdOpcode
    # Lane to access.
    getter lane : UInt8

    # Creates the instruction.
    def initialize(@simd_opcode : SimdOpcode, @lane : UInt8)
      super(Opcode::SimdPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @simd_opcode.to_name
    end
  end

  # A vector load or store.
  class SimdMemInstruction < Instruction
    # The operation.
    getter simd_opcode : SimdOpcode
    # Address immediates.
    getter memarg : MemArg

    # Creates the instruction.
    def initialize(@simd_opcode : SimdOpcode, @memarg : MemArg)
      super(Opcode::SimdPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @simd_opcode.to_name
    end
  end

  # A load or store of a single lane.
  class SimdMemLaneInstruction < Instruction
    # The operation.
    getter simd_opcode : SimdOpcode
    # Address immediates.
    getter memarg : MemArg
    # Lane to access.
    getter lane : UInt8

    # Creates the instruction.
    def initialize(@simd_opcode : SimdOpcode, @memarg : MemArg, @lane : UInt8)
      super(Opcode::SimdPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @simd_opcode.to_name
    end
  end
end
