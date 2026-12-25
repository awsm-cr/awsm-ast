module Awsm::AST
  # A sequence of instructions.
  alias Expression = Array(Instruction)

  # The type of a structured control instruction: no result, one result, or a
  # function type from the type section.
  #
  # ```
  # Awsm::AST::BlockType.empty
  # Awsm::AST::BlockType.value(Awsm::Types::ValueType::I32)
  # Awsm::AST::BlockType.type_idx(0_u32)
  # ```
  struct BlockType
    # The three forms a block type can take.
    enum Kind : UInt8
      Empty
      ValueType
      TypeIndex
    end

    # Which form this is.
    getter kind : Kind
    # The result, for `Kind::ValueType`.
    getter value_type : Types::ValueType?
    # The type section index, for `Kind::TypeIndex`.
    getter type_index : UInt32?

    private def initialize(@kind : Kind, @value_type : Types::ValueType?, @type_index : UInt32?)
    end

    # A block without parameters and results.
    def self.empty : BlockType
      new(Kind::Empty, nil, nil)
    end

    # A block without parameters and with one result.
    def self.value(type : Types::ValueType) : BlockType
      new(Kind::ValueType, type, nil)
    end

    # A block with the signature at *index* in the type section.
    def self.type_idx(index : UInt32) : BlockType
      new(Kind::TypeIndex, nil, index)
    end
  end

  # Immediates of an instruction that accesses memory.
  struct MemArg
    # Alignment hint as a power of two.
    getter align : UInt32
    # Constant added to the dynamic address.
    getter offset : UInt64
    # Memory to access.
    getter mem_idx : UInt32

    # Creates address immediates.
    def initialize(@align : UInt32, offset : Int, @mem_idx : UInt32 = 0_u32)
      @offset = offset.to_u64
    end
  end

  # Base class of all instructions.
  #
  # ```
  # add = Awsm::AST::SimpleInstruction.new(Awsm::AST::Opcode::I32Add)
  # add.name # => "i32.add"
  # ```
  abstract class Instruction
    # The opcode byte. Instructions that share a prefix byte report one of
    # `Opcode::GcPrefix`, `Opcode::FcPrefix`, `Opcode::SimdPrefix` or
    # `Opcode::AtomicPrefix`.
    getter opcode : Opcode

    # Creates an instruction with the given opcode.
    def initialize(@opcode : Opcode)
    end

    # Text format name of the instruction.
    def name : String
      @opcode.to_name
    end
  end

  # An instruction without immediate operands, such as `i32.add` or `return`.
  class SimpleInstruction < Instruction
    # Creates the instruction.
    def initialize(opcode : Opcode)
      super(opcode)
    end
  end

  # A `block` or `loop`.
  class BlockInstruction < Instruction
    # Parameters and results of the block.
    getter block_type : BlockType
    # Instructions inside the block.
    getter body : Expression

    # Creates the instruction.
    def initialize(opcode : Opcode, @block_type : BlockType, @body : Expression)
      super(opcode)
    end
  end

  # An `if` with its two branches. A missing `else` is an empty branch.
  class IfInstruction < Instruction
    # Parameters and results of both branches.
    getter block_type : BlockType
    # Instructions run when the condition is not zero.
    getter then_body : Expression
    # Instructions run when the condition is zero.
    getter else_body : Expression

    # Creates the instruction.
    def initialize(@block_type : BlockType, @then_body : Expression, @else_body : Expression)
      super(Opcode::If)
    end
  end

  # A branch to one label: `br`, `br_if`, `br_on_null` or `br_on_non_null`.
  class BrInstruction < Instruction
    # Target label, counted from the innermost block.
    getter label_idx : UInt32

    # Creates the instruction.
    def initialize(opcode : Opcode, @label_idx : UInt32)
      super(opcode)
    end
  end

  # `br_table`: a branch selected by an index.
  class BrTableInstruction < Instruction
    # Targets by index.
    getter labels : Array(UInt32)
    # Target when the index is out of range.
    getter default_label : UInt32

    # Creates the instruction.
    def initialize(@labels : Array(UInt32), @default_label : UInt32)
      super(Opcode::BrTable)
    end
  end

  # `call`: a direct call.
  class CallInstruction < Instruction
    # Function to call.
    getter func_idx : UInt32

    # Creates the instruction.
    def initialize(@func_idx : UInt32)
      super(Opcode::Call)
    end
  end

  # `call_indirect`: a call through a table.
  class CallIndirectInstruction < Instruction
    # Expected function type.
    getter type_idx : UInt32
    # Table holding the function.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(@type_idx : UInt32, @table_idx : UInt32 = 0_u32)
      super(Opcode::CallIndirect)
    end
  end

  # `return_call`: a direct tail call.
  class ReturnCallInstruction < Instruction
    # Function to call.
    getter func_idx : UInt32

    # Creates the instruction.
    def initialize(@func_idx : UInt32)
      super(Opcode::ReturnCall)
    end
  end

  # `return_call_indirect`: a tail call through a table.
  class ReturnCallIndirectInstruction < Instruction
    # Expected function type.
    getter type_idx : UInt32
    # Table holding the function.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(@type_idx : UInt32, @table_idx : UInt32 = 0_u32)
      super(Opcode::ReturnCallIndirect)
    end
  end

  # `call_ref`: a call through a function reference.
  class CallRefInstruction < Instruction
    # Type of the referenced function.
    getter type_idx : UInt32

    # Creates the instruction.
    def initialize(@type_idx : UInt32)
      super(Opcode::CallRef)
    end
  end

  # `return_call_ref`: a tail call through a function reference.
  class ReturnCallRefInstruction < Instruction
    # Type of the referenced function.
    getter type_idx : UInt32

    # Creates the instruction.
    def initialize(@type_idx : UInt32)
      super(Opcode::ReturnCallRef)
    end
  end

  # `throw`: raises an exception.
  class ThrowInstruction < Instruction
    # Tag of the exception.
    getter tag_idx : UInt32

    # Creates the instruction.
    def initialize(@tag_idx : UInt32)
      super(Opcode::Throw)
    end
  end

  # One handler of a `try_table`.
  struct CatchClause
    # Handler kinds. Each member's value is its binary encoding.
    enum Kind : UInt8
      Catch       = 0x00
      CatchRef    = 0x01
      CatchAll    = 0x02
      CatchAllRef = 0x03

      # Text format keyword.
      def to_wat : String
        to_s.underscore
      end

      # Whether the handler also receives the exception as an `exnref`.
      def ref? : Bool
        catch_ref? || catch_all_ref?
      end
    end

    # What the handler matches and passes on.
    getter kind : Kind
    # Tag to match, or `nil` for the handlers that catch everything.
    getter tag_idx : UInt32?
    # Branch target, counted from outside the `try_table`.
    getter label_idx : UInt32

    # Creates a handler.
    def initialize(@kind : Kind, @label_idx : UInt32, @tag_idx : UInt32? = nil)
    end
  end

  # `try_table`: a block with exception handlers.
  class TryTableInstruction < Instruction
    # Parameters and results of the block.
    getter block_type : BlockType
    # Handlers, tried in order.
    getter catches : Array(CatchClause)
    # Instructions inside the block.
    getter body : Expression

    # Creates the instruction.
    def initialize(@block_type : BlockType, @catches : Array(CatchClause), @body : Expression)
      super(Opcode::TryTable)
    end
  end

  # `select` with explicit operand types. Validation requires exactly one.
  class SelectTypedInstruction < Instruction
    # Declared operand types.
    getter types : Array(Types::ValueType)

    # Creates the instruction.
    def initialize(@types : Array(Types::ValueType))
      super(Opcode::SelectTyped)
    end
  end

  # Access to a local or global variable.
  class VarInstruction < Instruction
    # Index of the local or global.
    getter index : UInt32

    # Creates the instruction.
    def initialize(opcode : Opcode, @index : UInt32)
      super(opcode)
    end
  end

  # `table.get` or `table.set`.
  class TableInstruction < Instruction
    # Table to access.
    getter table_idx : UInt32

    # Creates the instruction.
    def initialize(opcode : Opcode, @table_idx : UInt32)
      super(opcode)
    end
  end

  # A scalar load or store.
  class MemoryInstruction < Instruction
    # Address immediates.
    getter memarg : MemArg

    # Creates the instruction.
    def initialize(opcode : Opcode, @memarg : MemArg)
      super(opcode)
    end
  end

  # `memory.size` or `memory.grow`.
  class MemorySizeGrowInstruction < Instruction
    # Memory to query or grow.
    getter mem_idx : UInt32

    # Creates the instruction.
    def initialize(opcode : Opcode, @mem_idx : UInt32 = 0_u32)
      super(opcode)
    end
  end

  # `i32.const`.
  class I32ConstInstruction < Instruction
    # The constant.
    getter value : Int32

    # Creates the instruction.
    def initialize(@value : Int32)
      super(Opcode::I32Const)
    end
  end

  # `i64.const`.
  class I64ConstInstruction < Instruction
    # The constant.
    getter value : Int64

    # Creates the instruction.
    def initialize(@value : Int64)
      super(Opcode::I64Const)
    end
  end

  # `f32.const`. NaN payloads are preserved.
  class F32ConstInstruction < Instruction
    # The constant.
    getter value : Float32

    # Creates the instruction.
    def initialize(@value : Float32)
      super(Opcode::F32Const)
    end
  end

  # `f64.const`. NaN payloads are preserved.
  class F64ConstInstruction < Instruction
    # The constant.
    getter value : Float64

    # Creates the instruction.
    def initialize(@value : Float64)
      super(Opcode::F64Const)
    end
  end

  # `ref.null`.
  class RefNullInstruction < Instruction
    # Heap type of the null reference.
    getter heap_type : Types::HeapType

    # Creates the instruction.
    def initialize(@heap_type : Types::HeapType)
      super(Opcode::RefNull)
    end
  end

  # `ref.func`.
  class RefFuncInstruction < Instruction
    # Function to refer to.
    getter func_idx : UInt32

    # Creates the instruction.
    def initialize(@func_idx : UInt32)
      super(Opcode::RefFunc)
    end
  end
end
