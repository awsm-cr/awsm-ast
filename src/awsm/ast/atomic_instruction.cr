module Awsm::AST
  # An atomic access to memory, `memory.atomic.wait32` and `wait64`, or
  # `memory.atomic.notify`.
  class AtomicMemInstruction < Instruction
    # The operation.
    getter atomic_opcode : AtomicOpcode
    # Address immediates.
    getter memarg : MemArg
    # Order relative to other accesses, if the instruction says it. It is
    # sequentially consistent otherwise. Waiting and notifying have no choice.
    getter ordering : MemoryOrdering?

    # Creates the instruction.
    def initialize(@atomic_opcode : AtomicOpcode, @memarg : MemArg, @ordering : MemoryOrdering? = nil)
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @atomic_opcode.to_name
    end
  end

  # `atomic.fence`, which orders the accesses around it.
  class AtomicFenceInstruction < Instruction
    # How strictly it orders them.
    getter ordering : MemoryOrdering

    # Creates the instruction.
    def initialize(@ordering : MemoryOrdering = MemoryOrdering::SeqCst)
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      AtomicOpcode::AtomicFence.to_name
    end
  end

  # `pause`, a hint that the thread is waiting in a loop. It does nothing else.
  class AtomicPauseInstruction < Instruction
    # Creates the instruction.
    def initialize
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      AtomicOpcode::Pause.to_name
    end
  end

  # `publish`, which passes on a reference. Threads that get it from this one without
  # synchronization see everything that was written before.
  class PublishInstruction < Instruction
    # Creates the instruction.
    def initialize
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      AtomicOpcode::Publish.to_name
    end
  end

  # `waitqueue.new`, `waitqueue.notify`, or an instruction that waits in a queue if a
  # global, a table, a struct, an array or memory still has a certain value.
  class WaitQueueInstruction < Instruction
    # The operation.
    getter wait_opcode : WaitQueueOpcode
    # Index of the global, table or memory, or of the struct or array type. 0 if the
    # instruction does not wait.
    getter index : UInt32
    # Position of the field in a struct, 0 for everything else.
    getter field_idx : UInt32

    # Creates the instruction.
    def initialize(@wait_opcode : WaitQueueOpcode, @index : UInt32 = 0_u32, @field_idx : UInt32 = 0_u32)
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @wait_opcode.to_name
    end
  end

  # An atomic access to a global, a table, a struct or an array.
  class AtomicObjectInstruction < Instruction
    # The operation.
    getter object_opcode : AtomicObjectOpcode
    # Order relative to other accesses.
    getter ordering : MemoryOrdering
    # Index of the global or table, or of the struct or array type.
    getter index : UInt32
    # Position of the field in a struct, 0 for everything else.
    getter field_idx : UInt32

    # Creates the instruction.
    def initialize(@object_opcode : AtomicObjectOpcode, @ordering : MemoryOrdering, @index : UInt32, @field_idx : UInt32 = 0_u32)
      super(Opcode::AtomicPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @object_opcode.to_name
    end
  end
end
