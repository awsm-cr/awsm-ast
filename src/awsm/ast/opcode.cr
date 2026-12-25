module Awsm::AST
  # Instructions with a one-byte opcode, plus the markers `GcPrefix`,
  # `FcPrefix`, `SimdPrefix` and `AtomicPrefix`, which are the
  # `Instruction#opcode` of instructions identified by a `GcOpcode`, `FcOpcode`,
  # `SimdOpcode` or `AtomicOpcode`.
  #
  # `Else` and `End` delimit blocks in the binary format and never appear as
  # instructions of their own.
  enum Opcode : UInt16
    Unreachable        = 0x00
    Nop                = 0x01
    Block              = 0x02
    Loop               = 0x03
    If                 = 0x04
    Else               = 0x05
    Throw              = 0x08
    ThrowRef           = 0x0A
    End                = 0x0B
    Br                 = 0x0C
    BrIf               = 0x0D
    BrTable            = 0x0E
    Return             = 0x0F
    Call               = 0x10
    CallIndirect       = 0x11
    ReturnCall         = 0x12
    ReturnCallIndirect = 0x13
    CallRef            = 0x14
    ReturnCallRef      = 0x15
    Drop               = 0x1A
    Select             = 0x1B
    SelectTyped        = 0x1C
    TryTable           = 0x1F
    LocalGet           = 0x20
    LocalSet           = 0x21
    LocalTee           = 0x22
    GlobalGet          = 0x23
    GlobalSet          = 0x24
    TableGet           = 0x25
    TableSet           = 0x26
    I32Load            = 0x28
    I64Load            = 0x29
    F32Load            = 0x2A
    F64Load            = 0x2B
    I32Load8S          = 0x2C
    I32Load8U          = 0x2D
    I32Load16S         = 0x2E
    I32Load16U         = 0x2F
    I64Load8S          = 0x30
    I64Load8U          = 0x31
    I64Load16S         = 0x32
    I64Load16U         = 0x33
    I64Load32S         = 0x34
    I64Load32U         = 0x35
    I32Store           = 0x36
    I64Store           = 0x37
    F32Store           = 0x38
    F64Store           = 0x39
    I32Store8          = 0x3A
    I32Store16         = 0x3B
    I64Store8          = 0x3C
    I64Store16         = 0x3D
    I64Store32         = 0x3E
    MemorySize         = 0x3F
    MemoryGrow         = 0x40
    I32Const           = 0x41
    I64Const           = 0x42
    F32Const           = 0x43
    F64Const           = 0x44
    I32Eqz             = 0x45
    I32Eq              = 0x46
    I32Ne              = 0x47
    I32LtS             = 0x48
    I32LtU             = 0x49
    I32GtS             = 0x4A
    I32GtU             = 0x4B
    I32LeS             = 0x4C
    I32LeU             = 0x4D
    I32GeS             = 0x4E
    I32GeU             = 0x4F
    I64Eqz             = 0x50
    I64Eq              = 0x51
    I64Ne              = 0x52
    I64LtS             = 0x53
    I64LtU             = 0x54
    I64GtS             = 0x55
    I64GtU             = 0x56
    I64LeS             = 0x57
    I64LeU             = 0x58
    I64GeS             = 0x59
    I64GeU             = 0x5A
    F32Eq              = 0x5B
    F32Ne              = 0x5C
    F32Lt              = 0x5D
    F32Gt              = 0x5E
    F32Le              = 0x5F
    F32Ge              = 0x60
    F64Eq              = 0x61
    F64Ne              = 0x62
    F64Lt              = 0x63
    F64Gt              = 0x64
    F64Le              = 0x65
    F64Ge              = 0x66
    I32Clz             = 0x67
    I32Ctz             = 0x68
    I32Popcnt          = 0x69
    I32Add             = 0x6A
    I32Sub             = 0x6B
    I32Mul             = 0x6C
    I32DivS            = 0x6D
    I32DivU            = 0x6E
    I32RemS            = 0x6F
    I32RemU            = 0x70
    I32And             = 0x71
    I32Or              = 0x72
    I32Xor             = 0x73
    I32Shl             = 0x74
    I32ShrS            = 0x75
    I32ShrU            = 0x76
    I32Rotl            = 0x77
    I32Rotr            = 0x78
    I64Clz             = 0x79
    I64Ctz             = 0x7A
    I64Popcnt          = 0x7B
    I64Add             = 0x7C
    I64Sub             = 0x7D
    I64Mul             = 0x7E
    I64DivS            = 0x7F
    I64DivU            = 0x80
    I64RemS            = 0x81
    I64RemU            = 0x82
    I64And             = 0x83
    I64Or              = 0x84
    I64Xor             = 0x85
    I64Shl             = 0x86
    I64ShrS            = 0x87
    I64ShrU            = 0x88
    I64Rotl            = 0x89
    I64Rotr            = 0x8A
    F32Abs             = 0x8B
    F32Neg             = 0x8C
    F32Ceil            = 0x8D
    F32Floor           = 0x8E
    F32Trunc           = 0x8F
    F32Nearest         = 0x90
    F32Sqrt            = 0x91
    F32Add             = 0x92
    F32Sub             = 0x93
    F32Mul             = 0x94
    F32Div             = 0x95
    F32Min             = 0x96
    F32Max             = 0x97
    F32Copysign        = 0x98
    F64Abs             = 0x99
    F64Neg             = 0x9A
    F64Ceil            = 0x9B
    F64Floor           = 0x9C
    F64Trunc           = 0x9D
    F64Nearest         = 0x9E
    F64Sqrt            = 0x9F
    F64Add             = 0xA0
    F64Sub             = 0xA1
    F64Mul             = 0xA2
    F64Div             = 0xA3
    F64Min             = 0xA4
    F64Max             = 0xA5
    F64Copysign        = 0xA6
    I32WrapI64         = 0xA7
    I32TruncF32S       = 0xA8
    I32TruncF32U       = 0xA9
    I32TruncF64S       = 0xAA
    I32TruncF64U       = 0xAB
    I64ExtendI32S      = 0xAC
    I64ExtendI32U      = 0xAD
    I64TruncF32S       = 0xAE
    I64TruncF32U       = 0xAF
    I64TruncF64S       = 0xB0
    I64TruncF64U       = 0xB1
    F32ConvertI32S     = 0xB2
    F32ConvertI32U     = 0xB3
    F32ConvertI64S     = 0xB4
    F32ConvertI64U     = 0xB5
    F32DemoteF64       = 0xB6
    F64ConvertI32S     = 0xB7
    F64ConvertI32U     = 0xB8
    F64ConvertI64S     = 0xB9
    F64ConvertI64U     = 0xBA
    F64PromoteF32      = 0xBB
    I32ReinterpretF32  = 0xBC
    I64ReinterpretF64  = 0xBD
    F32ReinterpretI32  = 0xBE
    F64ReinterpretI64  = 0xBF
    I32Extend8S        = 0xC0
    I32Extend16S       = 0xC1
    I64Extend8S        = 0xC2
    I64Extend16S       = 0xC3
    I64Extend32S       = 0xC4
    RefNull            = 0xD0
    RefIsNull          = 0xD1
    RefFunc            = 0xD2
    RefEq              = 0xD3
    RefAsNonNull       = 0xD4
    BrOnNull           = 0xD5
    BrOnNonNull        = 0xD6

    # Marks a `GcOpcode` instruction (binary prefix `0xFB`).
    GcPrefix = 0xFB
    # Marks an `FcOpcode` instruction (binary prefix `0xFC`).
    FcPrefix = 0xFC
    # Marks a `SimdOpcode` instruction (binary prefix `0xFD`).
    SimdPrefix = 0xFD
    # Marks an `AtomicOpcode` instruction (binary prefix `0xFE`).
    AtomicPrefix = 0xFE

    # Text format name, for example `"i32.sub"`.
    def to_name : String
      OPCODE_NAMES[self]
    end

    # Number of bytes a scalar load or store accesses, which is also its
    # natural alignment. `nil` for other instructions.
    def access_size : Int32?
      case self
      when .i32_load8_s?, .i32_load8_u?, .i32_store8?, .i64_load8_s?, .i64_load8_u?, .i64_store8?          then 1
      when .i32_load16_s?, .i32_load16_u?, .i32_store16?, .i64_load16_s?, .i64_load16_u?, .i64_store16?    then 2
      when .i32_load?, .i32_store?, .f32_load?, .f32_store?, .i64_load32_s?, .i64_load32_u?, .i64_store32? then 4
      when .i64_load?, .i64_store?, .f64_load?, .f64_store?                                                then 8
      end
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : Opcode?
      OPCODE_NAMES_INDEX[name]?
    end
  end

  private OPCODE_NAMES = {
    Opcode::Unreachable        => "unreachable",
    Opcode::Nop                => "nop",
    Opcode::Block              => "block",
    Opcode::Loop               => "loop",
    Opcode::If                 => "if",
    Opcode::Else               => "else",
    Opcode::Throw              => "throw",
    Opcode::ThrowRef           => "throw_ref",
    Opcode::End                => "end",
    Opcode::Br                 => "br",
    Opcode::BrIf               => "br_if",
    Opcode::BrTable            => "br_table",
    Opcode::Return             => "return",
    Opcode::Call               => "call",
    Opcode::CallIndirect       => "call_indirect",
    Opcode::ReturnCall         => "return_call",
    Opcode::ReturnCallIndirect => "return_call_indirect",
    Opcode::CallRef            => "call_ref",
    Opcode::ReturnCallRef      => "return_call_ref",
    Opcode::Drop               => "drop",
    Opcode::Select             => "select",
    Opcode::SelectTyped        => "select",
    Opcode::TryTable           => "try_table",
    Opcode::LocalGet           => "local.get",
    Opcode::LocalSet           => "local.set",
    Opcode::LocalTee           => "local.tee",
    Opcode::GlobalGet          => "global.get",
    Opcode::GlobalSet          => "global.set",
    Opcode::TableGet           => "table.get",
    Opcode::TableSet           => "table.set",
    Opcode::I32Load            => "i32.load",
    Opcode::I64Load            => "i64.load",
    Opcode::F32Load            => "f32.load",
    Opcode::F64Load            => "f64.load",
    Opcode::I32Load8S          => "i32.load8_s",
    Opcode::I32Load8U          => "i32.load8_u",
    Opcode::I32Load16S         => "i32.load16_s",
    Opcode::I32Load16U         => "i32.load16_u",
    Opcode::I64Load8S          => "i64.load8_s",
    Opcode::I64Load8U          => "i64.load8_u",
    Opcode::I64Load16S         => "i64.load16_s",
    Opcode::I64Load16U         => "i64.load16_u",
    Opcode::I64Load32S         => "i64.load32_s",
    Opcode::I64Load32U         => "i64.load32_u",
    Opcode::I32Store           => "i32.store",
    Opcode::I64Store           => "i64.store",
    Opcode::F32Store           => "f32.store",
    Opcode::F64Store           => "f64.store",
    Opcode::I32Store8          => "i32.store8",
    Opcode::I32Store16         => "i32.store16",
    Opcode::I64Store8          => "i64.store8",
    Opcode::I64Store16         => "i64.store16",
    Opcode::I64Store32         => "i64.store32",
    Opcode::MemorySize         => "memory.size",
    Opcode::MemoryGrow         => "memory.grow",
    Opcode::I32Const           => "i32.const",
    Opcode::I64Const           => "i64.const",
    Opcode::F32Const           => "f32.const",
    Opcode::F64Const           => "f64.const",
    Opcode::I32Eqz             => "i32.eqz",
    Opcode::I32Eq              => "i32.eq",
    Opcode::I32Ne              => "i32.ne",
    Opcode::I32LtS             => "i32.lt_s",
    Opcode::I32LtU             => "i32.lt_u",
    Opcode::I32GtS             => "i32.gt_s",
    Opcode::I32GtU             => "i32.gt_u",
    Opcode::I32LeS             => "i32.le_s",
    Opcode::I32LeU             => "i32.le_u",
    Opcode::I32GeS             => "i32.ge_s",
    Opcode::I32GeU             => "i32.ge_u",
    Opcode::I64Eqz             => "i64.eqz",
    Opcode::I64Eq              => "i64.eq",
    Opcode::I64Ne              => "i64.ne",
    Opcode::I64LtS             => "i64.lt_s",
    Opcode::I64LtU             => "i64.lt_u",
    Opcode::I64GtS             => "i64.gt_s",
    Opcode::I64GtU             => "i64.gt_u",
    Opcode::I64LeS             => "i64.le_s",
    Opcode::I64LeU             => "i64.le_u",
    Opcode::I64GeS             => "i64.ge_s",
    Opcode::I64GeU             => "i64.ge_u",
    Opcode::F32Eq              => "f32.eq",
    Opcode::F32Ne              => "f32.ne",
    Opcode::F32Lt              => "f32.lt",
    Opcode::F32Gt              => "f32.gt",
    Opcode::F32Le              => "f32.le",
    Opcode::F32Ge              => "f32.ge",
    Opcode::F64Eq              => "f64.eq",
    Opcode::F64Ne              => "f64.ne",
    Opcode::F64Lt              => "f64.lt",
    Opcode::F64Gt              => "f64.gt",
    Opcode::F64Le              => "f64.le",
    Opcode::F64Ge              => "f64.ge",
    Opcode::I32Clz             => "i32.clz",
    Opcode::I32Ctz             => "i32.ctz",
    Opcode::I32Popcnt          => "i32.popcnt",
    Opcode::I32Add             => "i32.add",
    Opcode::I32Sub             => "i32.sub",
    Opcode::I32Mul             => "i32.mul",
    Opcode::I32DivS            => "i32.div_s",
    Opcode::I32DivU            => "i32.div_u",
    Opcode::I32RemS            => "i32.rem_s",
    Opcode::I32RemU            => "i32.rem_u",
    Opcode::I32And             => "i32.and",
    Opcode::I32Or              => "i32.or",
    Opcode::I32Xor             => "i32.xor",
    Opcode::I32Shl             => "i32.shl",
    Opcode::I32ShrS            => "i32.shr_s",
    Opcode::I32ShrU            => "i32.shr_u",
    Opcode::I32Rotl            => "i32.rotl",
    Opcode::I32Rotr            => "i32.rotr",
    Opcode::I64Clz             => "i64.clz",
    Opcode::I64Ctz             => "i64.ctz",
    Opcode::I64Popcnt          => "i64.popcnt",
    Opcode::I64Add             => "i64.add",
    Opcode::I64Sub             => "i64.sub",
    Opcode::I64Mul             => "i64.mul",
    Opcode::I64DivS            => "i64.div_s",
    Opcode::I64DivU            => "i64.div_u",
    Opcode::I64RemS            => "i64.rem_s",
    Opcode::I64RemU            => "i64.rem_u",
    Opcode::I64And             => "i64.and",
    Opcode::I64Or              => "i64.or",
    Opcode::I64Xor             => "i64.xor",
    Opcode::I64Shl             => "i64.shl",
    Opcode::I64ShrS            => "i64.shr_s",
    Opcode::I64ShrU            => "i64.shr_u",
    Opcode::I64Rotl            => "i64.rotl",
    Opcode::I64Rotr            => "i64.rotr",
    Opcode::F32Abs             => "f32.abs",
    Opcode::F32Neg             => "f32.neg",
    Opcode::F32Ceil            => "f32.ceil",
    Opcode::F32Floor           => "f32.floor",
    Opcode::F32Trunc           => "f32.trunc",
    Opcode::F32Nearest         => "f32.nearest",
    Opcode::F32Sqrt            => "f32.sqrt",
    Opcode::F32Add             => "f32.add",
    Opcode::F32Sub             => "f32.sub",
    Opcode::F32Mul             => "f32.mul",
    Opcode::F32Div             => "f32.div",
    Opcode::F32Min             => "f32.min",
    Opcode::F32Max             => "f32.max",
    Opcode::F32Copysign        => "f32.copysign",
    Opcode::F64Abs             => "f64.abs",
    Opcode::F64Neg             => "f64.neg",
    Opcode::F64Ceil            => "f64.ceil",
    Opcode::F64Floor           => "f64.floor",
    Opcode::F64Trunc           => "f64.trunc",
    Opcode::F64Nearest         => "f64.nearest",
    Opcode::F64Sqrt            => "f64.sqrt",
    Opcode::F64Add             => "f64.add",
    Opcode::F64Sub             => "f64.sub",
    Opcode::F64Mul             => "f64.mul",
    Opcode::F64Div             => "f64.div",
    Opcode::F64Min             => "f64.min",
    Opcode::F64Max             => "f64.max",
    Opcode::F64Copysign        => "f64.copysign",
    Opcode::I32WrapI64         => "i32.wrap_i64",
    Opcode::I32TruncF32S       => "i32.trunc_f32_s",
    Opcode::I32TruncF32U       => "i32.trunc_f32_u",
    Opcode::I32TruncF64S       => "i32.trunc_f64_s",
    Opcode::I32TruncF64U       => "i32.trunc_f64_u",
    Opcode::I64ExtendI32S      => "i64.extend_i32_s",
    Opcode::I64ExtendI32U      => "i64.extend_i32_u",
    Opcode::I64TruncF32S       => "i64.trunc_f32_s",
    Opcode::I64TruncF32U       => "i64.trunc_f32_u",
    Opcode::I64TruncF64S       => "i64.trunc_f64_s",
    Opcode::I64TruncF64U       => "i64.trunc_f64_u",
    Opcode::F32ConvertI32S     => "f32.convert_i32_s",
    Opcode::F32ConvertI32U     => "f32.convert_i32_u",
    Opcode::F32ConvertI64S     => "f32.convert_i64_s",
    Opcode::F32ConvertI64U     => "f32.convert_i64_u",
    Opcode::F32DemoteF64       => "f32.demote_f64",
    Opcode::F64ConvertI32S     => "f64.convert_i32_s",
    Opcode::F64ConvertI32U     => "f64.convert_i32_u",
    Opcode::F64ConvertI64S     => "f64.convert_i64_s",
    Opcode::F64ConvertI64U     => "f64.convert_i64_u",
    Opcode::F64PromoteF32      => "f64.promote_f32",
    Opcode::I32ReinterpretF32  => "i32.reinterpret_f32",
    Opcode::I64ReinterpretF64  => "i64.reinterpret_f64",
    Opcode::F32ReinterpretI32  => "f32.reinterpret_i32",
    Opcode::F64ReinterpretI64  => "f64.reinterpret_i64",
    Opcode::I32Extend8S        => "i32.extend8_s",
    Opcode::I32Extend16S       => "i32.extend16_s",
    Opcode::I64Extend8S        => "i64.extend8_s",
    Opcode::I64Extend16S       => "i64.extend16_s",
    Opcode::I64Extend32S       => "i64.extend32_s",
    Opcode::RefNull            => "ref.null",
    Opcode::RefIsNull          => "ref.is_null",
    Opcode::RefFunc            => "ref.func",
    Opcode::RefEq              => "ref.eq",
    Opcode::RefAsNonNull       => "ref.as_non_null",
    Opcode::BrOnNull           => "br_on_null",
    Opcode::BrOnNonNull        => "br_on_non_null",
    Opcode::GcPrefix           => "gc prefix",
    Opcode::FcPrefix           => "fc prefix",
    Opcode::SimdPrefix         => "simd prefix",
    Opcode::AtomicPrefix       => "atomic prefix",
  }

  private OPCODE_NAMES_INDEX = OPCODE_NAMES.to_a.reverse!.to_h { |opcode, name| {name, opcode} }

  # Instructions behind the `0xFC` prefix: saturating truncation and bulk
  # memory and table operations.
  enum FcOpcode : UInt32
    I32TruncSatF32S = 0x00
    I32TruncSatF32U = 0x01
    I32TruncSatF64S = 0x02
    I32TruncSatF64U = 0x03
    I64TruncSatF32S = 0x04
    I64TruncSatF32U = 0x05
    I64TruncSatF64S = 0x06
    I64TruncSatF64U = 0x07
    MemoryInit      = 0x08
    DataDrop        = 0x09
    MemoryCopy      = 0x0A
    MemoryFill      = 0x0B
    TableInit       = 0x0C
    ElemDrop        = 0x0D
    TableCopy       = 0x0E
    TableGrow       = 0x0F
    TableSize       = 0x10
    TableFill       = 0x11

    # Text format name, for example `"data.drop"`.
    def to_name : String
      FC_OPCODE_NAMES[self]
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : FcOpcode?
      FC_OPCODE_NAMES_INDEX[name]?
    end
  end

  private FC_OPCODE_NAMES = {
    FcOpcode::I32TruncSatF32S => "i32.trunc_sat_f32_s",
    FcOpcode::I32TruncSatF32U => "i32.trunc_sat_f32_u",
    FcOpcode::I32TruncSatF64S => "i32.trunc_sat_f64_s",
    FcOpcode::I32TruncSatF64U => "i32.trunc_sat_f64_u",
    FcOpcode::I64TruncSatF32S => "i64.trunc_sat_f32_s",
    FcOpcode::I64TruncSatF32U => "i64.trunc_sat_f32_u",
    FcOpcode::I64TruncSatF64S => "i64.trunc_sat_f64_s",
    FcOpcode::I64TruncSatF64U => "i64.trunc_sat_f64_u",
    FcOpcode::MemoryInit      => "memory.init",
    FcOpcode::DataDrop        => "data.drop",
    FcOpcode::MemoryCopy      => "memory.copy",
    FcOpcode::MemoryFill      => "memory.fill",
    FcOpcode::TableInit       => "table.init",
    FcOpcode::ElemDrop        => "elem.drop",
    FcOpcode::TableCopy       => "table.copy",
    FcOpcode::TableGrow       => "table.grow",
    FcOpcode::TableSize       => "table.size",
    FcOpcode::TableFill       => "table.fill",
  }

  private FC_OPCODE_NAMES_INDEX = FC_OPCODE_NAMES.to_a.reverse!.to_h { |opcode, name| {name, opcode} }
end
