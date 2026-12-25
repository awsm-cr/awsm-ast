module Awsm::AST
  # An atomic access to memory, `memory.atomic.wait32` and `wait64`, or
  # `memory.atomic.notify`.
  class AtomicMemInstruction < Instruction
    # The operation.
    getter atomic_opcode : AtomicOpcode
    # Address immediates.
    getter memarg : MemArg

    # Creates the instruction.
    def initialize(@atomic_opcode : AtomicOpcode, @memarg : MemArg)
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @atomic_opcode.to_name
    end
  end

  # `atomic.fence`, which orders the accesses around it.
  class AtomicFenceInstruction < Instruction
    # Creates the instruction.
    def initialize
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      AtomicOpcode::AtomicFence.to_name
    end
  end
end
