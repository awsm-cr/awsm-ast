module Awsm::AST
  # --- Tail Calls (Wasm 3.0) ---

  # return_call func_idx (0x12)
  class ReturnCallInstruction < Instruction
    getter func_idx : UInt32

    def initialize(@func_idx : UInt32)
      super(Opcode::ReturnCall)
    end
  end

  # return_call_indirect type_idx table_idx (0x13)
  class ReturnCallIndirectInstruction < Instruction
    getter type_idx : UInt32
    getter table_idx : UInt32

    def initialize(@type_idx : UInt32, @table_idx : UInt32 = 0_u32)
      super(Opcode::ReturnCallIndirect)
    end
  end

  # --- Typed Function References (Wasm 3.0) ---

  # call_ref type_idx (0x14)
  class CallRefInstruction < Instruction
    getter type_idx : UInt32

    def initialize(@type_idx : UInt32)
      super(Opcode::CallRef)
    end
  end

  # return_call_ref type_idx (0x15)
  class ReturnCallRefInstruction < Instruction
    getter type_idx : UInt32

    def initialize(@type_idx : UInt32)
      super(Opcode::ReturnCallRef)
    end
  end

  # br_on_null label_idx (0xD5) / br_on_non_null label_idx (0xD6)
  class BrOnNullInstruction < Instruction
    getter label_idx : UInt32

    def initialize(opcode : Opcode, @label_idx : UInt32)
      super(opcode)
    end
  end

  # --- Exception Handling (Wasm 3.0) ---

  # throw tag_idx (0x08)
  class ThrowInstruction < Instruction
    getter tag_idx : UInt32

    def initialize(@tag_idx : UInt32)
      super(Opcode::Throw)
    end
  end

  # Catch clause for try_table (0x1F)
  struct CatchClause
    enum Kind : UInt8
      Catch       = 0x00 # catch tag_idx label_idx
      CatchRef    = 0x01 # catch_ref tag_idx label_idx
      CatchAll    = 0x02 # catch_all label_idx
      CatchAllRef = 0x03 # catch_all_ref label_idx
    end

    getter kind : Kind
    getter tag_idx : UInt32?
    getter label_idx : UInt32

    def initialize(@kind : Kind, @label_idx : UInt32, @tag_idx : UInt32? = nil)
    end
  end

  # try_table block_type catches body end (0x1F)
  class TryTableInstruction < Instruction
    getter block_type : BlockType
    getter catches : Array(CatchClause)
    getter body : Expression

    def initialize(@block_type : BlockType, @catches : Array(CatchClause), @body : Expression)
      super(Opcode::TryTable)
    end
  end

  # --- WasmGC (0xFB prefix, Wasm 3.0) ---

  enum GcOpcode : UInt32
    StructNew        = 0x00
    StructNewDefault = 0x01
    StructGet        = 0x02
    StructGetS       = 0x03
    StructGetU       = 0x04
    StructSet        = 0x05
    ArrayNew         = 0x06
    ArrayNewDefault  = 0x07
    ArrayNewFixed    = 0x08
    ArrayNewData     = 0x09
    ArrayNewElem     = 0x0A
    ArrayGet         = 0x0B
    ArrayGetS        = 0x0C
    ArrayGetU        = 0x0D
    ArraySet         = 0x0E
    ArrayLen         = 0x0F
    ArrayFill        = 0x10
    ArrayCopy        = 0x11
    ArrayInitData    = 0x12
    ArrayInitElem    = 0x13
    RefTest          = 0x14
    RefTestNull      = 0x15
    RefCast          = 0x16
    RefCastNull      = 0x17
    BrOnCast         = 0x18
    BrOnCastFail     = 0x19
    AnyConvertExtern = 0x1A
    ExternConvertAny = 0x1B
    RefI31           = 0x1C
    I31GetS          = 0x1D
    I31GetU          = 0x1E

    def self.from_name(name : String) : GcOpcode?
      GC_NAME_TO_OPCODE[name]?
    end

    def to_name : String
      GC_OPCODE_TO_NAME[self]? || "gc_0x#{value.to_s(16)}"
    end
  end

  GC_NAME_TO_OPCODE = {
    "struct.new"         => GcOpcode::StructNew,
    "struct.new_default" => GcOpcode::StructNewDefault,
    "struct.get"         => GcOpcode::StructGet,
    "struct.get_s"       => GcOpcode::StructGetS,
    "struct.get_u"       => GcOpcode::StructGetU,
    "struct.set"         => GcOpcode::StructSet,
    "array.new"          => GcOpcode::ArrayNew,
    "array.new_default"  => GcOpcode::ArrayNewDefault,
    "array.new_fixed"    => GcOpcode::ArrayNewFixed,
    "array.new_data"     => GcOpcode::ArrayNewData,
    "array.new_elem"     => GcOpcode::ArrayNewElem,
    "array.get"          => GcOpcode::ArrayGet,
    "array.get_s"        => GcOpcode::ArrayGetS,
    "array.get_u"        => GcOpcode::ArrayGetU,
    "array.set"          => GcOpcode::ArraySet,
    "array.len"          => GcOpcode::ArrayLen,
    "array.fill"         => GcOpcode::ArrayFill,
    "array.copy"         => GcOpcode::ArrayCopy,
    "array.init_data"    => GcOpcode::ArrayInitData,
    "array.init_elem"    => GcOpcode::ArrayInitElem,
    "ref.test"           => GcOpcode::RefTest,
    "ref.cast"           => GcOpcode::RefCast,
    "br_on_cast"         => GcOpcode::BrOnCast,
    "br_on_cast_fail"    => GcOpcode::BrOnCastFail,
    "any.convert_extern" => GcOpcode::AnyConvertExtern,
    "extern.convert_any" => GcOpcode::ExternConvertAny,
    "ref.i31"            => GcOpcode::RefI31,
    "i31.get_s"          => GcOpcode::I31GetS,
    "i31.get_u"          => GcOpcode::I31GetU,
  }

  GC_OPCODE_TO_NAME = GC_NAME_TO_OPCODE.invert

  # Simple GC instruction with no immediates (array.len, ref.i31, i31.get_s/u, any.convert_extern, extern.convert_any)
  class GcSimpleInstruction < Instruction
    getter gc_opcode : GcOpcode

    def initialize(@gc_opcode : GcOpcode)
      super(Opcode::Nop)
    end
  end

  # GC instruction with a single type_idx immediate (struct.new, struct.new_default, array.new, array.new_default, array.get*, array.set, array.fill)
  class GcTypeInstruction < Instruction
    getter gc_opcode : GcOpcode
    getter type_idx : UInt32

    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # GC struct field instruction: struct.get / struct.get_s / struct.get_u / struct.set
  class GcStructFieldInstruction < Instruction
    getter gc_opcode : GcOpcode
    getter type_idx : UInt32
    getter field_idx : UInt32

    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32, @field_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # GC array.new_fixed type_idx count
  class GcArrayNewFixedInstruction < Instruction
    getter type_idx : UInt32
    getter count : UInt32

    def initialize(@type_idx : UInt32, @count : UInt32)
      super(Opcode::Nop)
    end
  end

  # GC array.new_data / array.new_elem / array.init_data / array.init_elem
  class GcArraySegInstruction < Instruction
    getter gc_opcode : GcOpcode
    getter type_idx : UInt32
    getter seg_idx : UInt32

    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32, @seg_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # GC array.copy dst_type_idx src_type_idx
  class GcArrayCopyInstruction < Instruction
    getter dst_type_idx : UInt32
    getter src_type_idx : UInt32

    def initialize(@dst_type_idx : UInt32, @src_type_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # GC ref.test / ref.test null / ref.cast / ref.cast null
  class GcRefCastInstruction < Instruction
    getter gc_opcode : GcOpcode
    getter heap_type : Types::HeapType

    def initialize(@gc_opcode : GcOpcode, @heap_type : Types::HeapType)
      super(Opcode::Nop)
    end

    def nullable? : Bool
      @gc_opcode.ref_test_null? || @gc_opcode.ref_cast_null?
    end
  end

  # GC br_on_cast / br_on_cast_fail
  class GcBrOnCastInstruction < Instruction
    getter gc_opcode : GcOpcode
    getter flags : UInt8
    getter label_idx : UInt32
    getter source_type : Types::HeapType
    getter target_type : Types::HeapType

    def initialize(@gc_opcode : GcOpcode, @flags : UInt8, @label_idx : UInt32,
                   @source_type : Types::HeapType, @target_type : Types::HeapType)
      super(Opcode::Nop)
    end

    def source_nullable? : Bool
      (@flags & 0x01_u8) != 0
    end

    def target_nullable? : Bool
      (@flags & 0x02_u8) != 0
    end
  end
end
