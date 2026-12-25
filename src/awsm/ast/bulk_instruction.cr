# The syntax tree of a core module. See `AST::Module`.
module Awsm::AST
  # A saturating float to integer truncation.
  class FcInstruction < Instruction
    # The conversion.
    getter fc_opcode : FcOpcode

    # Creates the instruction.
    def initialize(@fc_opcode : FcOpcode)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      @fc_opcode.to_name
    end
  end

  # `memory.init`: copies from a data segment.
  class MemoryInitInstruction < Instruction
    # Source segment.
    getter data_idx : UInt32
    # Destination memory.
    getter mem_idx : UInt32

    # Creates the instruction.
    def initialize(@data_idx : UInt32, @mem_idx : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::MemoryInit.to_name
    end
  end

  # `data.drop`.
  class DataDropInstruction < Instruction
    # Segment to drop.
    getter data_idx : UInt32

    # Creates the instruction.
    def initialize(@data_idx : UInt32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::DataDrop.to_name
    end
  end

  # `memory.copy`.
  class MemoryCopyInstruction < Instruction
    # Destination memory.
    getter dest_mem : UInt32
    # Source memory.
    getter src_mem : UInt32

    # Creates the instruction.
    def initialize(@dest_mem : UInt32 = 0_u32, @src_mem : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::MemoryCopy.to_name
    end
  end

  # `memory.fill`.
  class MemoryFillInstruction < Instruction
    # Memory to fill.
    getter mem_idx : UInt32

    # Creates the instruction.
    def initialize(@mem_idx : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::MemoryFill.to_name
    end
  end

  # `table.init`: copies from an element segment.
  class TableInitInstruction < Instruction
    # Source segment.
    getter elem_idx : UInt32
    # Destination table.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(@elem_idx : UInt32, @table_idx : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::TableInit.to_name
    end
  end

  # `elem.drop`.
  class ElemDropInstruction < Instruction
    # Segment to drop.
    getter elem_idx : UInt32

    # Creates the instruction.
    def initialize(@elem_idx : UInt32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::ElemDrop.to_name
    end
  end

  # `table.copy`.
  class TableCopyInstruction < Instruction
    # Destination table.
    getter dest_table : UInt32
    # Source table.
    getter src_table : UInt32

    # Creates the instruction.
    def initialize(@dest_table : UInt32 = 0_u32, @src_table : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::TableCopy.to_name
    end
  end

  # `table.grow`.
  class TableGrowInstruction < Instruction
    # Table to grow.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(@table_idx : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::TableGrow.to_name
    end
  end

  # `table.size`.
  class TableSizeInstruction < Instruction
    # Table to query.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(@table_idx : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::TableSize.to_name
    end
  end

  # `table.fill`.
  class TableFillInstruction < Instruction
    # Table to fill.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(@table_idx : UInt32 = 0_u32)
      super(Opcode::FcPrefix)
    end

    # Text format name of the instruction.
    def name : String
      FcOpcode::TableFill.to_name
    end
  end
end
