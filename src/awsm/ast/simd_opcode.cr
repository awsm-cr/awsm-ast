module Awsm::AST
  # Vector instructions behind the `0xFD` prefix. Members from
  # `I8x16RelaxedSwizzle` on are the relaxed ones.
  enum SimdOpcode : UInt32
    V128Load                      =  0x00
    V128Load8x8S                  =  0x01
    V128Load8x8U                  =  0x02
    V128Load16x4S                 =  0x03
    V128Load16x4U                 =  0x04
    V128Load32x2S                 =  0x05
    V128Load32x2U                 =  0x06
    V128Load8Splat                =  0x07
    V128Load16Splat               =  0x08
    V128Load32Splat               =  0x09
    V128Load64Splat               =  0x0A
    V128Store                     =  0x0B
    V128Const                     =  0x0C
    I8x16Shuffle                  =  0x0D
    I8x16Swizzle                  =  0x0E
    I8x16Splat                    =  0x0F
    I16x8Splat                    =  0x10
    I32x4Splat                    =  0x11
    I64x2Splat                    =  0x12
    F32x4Splat                    =  0x13
    F64x2Splat                    =  0x14
    I8x16ExtractLaneS             =  0x15
    I8x16ExtractLaneU             =  0x16
    I8x16ReplaceLane              =  0x17
    I16x8ExtractLaneS             =  0x18
    I16x8ExtractLaneU             =  0x19
    I16x8ReplaceLane              =  0x1A
    I32x4ExtractLane              =  0x1B
    I32x4ReplaceLane              =  0x1C
    I64x2ExtractLane              =  0x1D
    I64x2ReplaceLane              =  0x1E
    F32x4ExtractLane              =  0x1F
    F32x4ReplaceLane              =  0x20
    F64x2ExtractLane              =  0x21
    F64x2ReplaceLane              =  0x22
    I8x16Eq                       =  0x23
    I8x16Ne                       =  0x24
    I8x16LtS                      =  0x25
    I8x16LtU                      =  0x26
    I8x16GtS                      =  0x27
    I8x16GtU                      =  0x28
    I8x16LeS                      =  0x29
    I8x16LeU                      =  0x2A
    I8x16GeS                      =  0x2B
    I8x16GeU                      =  0x2C
    I16x8Eq                       =  0x2D
    I16x8Ne                       =  0x2E
    I16x8LtS                      =  0x2F
    I16x8LtU                      =  0x30
    I16x8GtS                      =  0x31
    I16x8GtU                      =  0x32
    I16x8LeS                      =  0x33
    I16x8LeU                      =  0x34
    I16x8GeS                      =  0x35
    I16x8GeU                      =  0x36
    I32x4Eq                       =  0x37
    I32x4Ne                       =  0x38
    I32x4LtS                      =  0x39
    I32x4LtU                      =  0x3A
    I32x4GtS                      =  0x3B
    I32x4GtU                      =  0x3C
    I32x4LeS                      =  0x3D
    I32x4LeU                      =  0x3E
    I32x4GeS                      =  0x3F
    I32x4GeU                      =  0x40
    F32x4Eq                       =  0x41
    F32x4Ne                       =  0x42
    F32x4Lt                       =  0x43
    F32x4Gt                       =  0x44
    F32x4Le                       =  0x45
    F32x4Ge                       =  0x46
    F64x2Eq                       =  0x47
    F64x2Ne                       =  0x48
    F64x2Lt                       =  0x49
    F64x2Gt                       =  0x4A
    F64x2Le                       =  0x4B
    F64x2Ge                       =  0x4C
    V128Not                       =  0x4D
    V128And                       =  0x4E
    V128Andnot                    =  0x4F
    V128Or                        =  0x50
    V128Xor                       =  0x51
    V128Bitselect                 =  0x52
    V128AnyTrue                   =  0x53
    V128Load8Lane                 =  0x54
    V128Load16Lane                =  0x55
    V128Load32Lane                =  0x56
    V128Load64Lane                =  0x57
    V128Store8Lane                =  0x58
    V128Store16Lane               =  0x59
    V128Store32Lane               =  0x5A
    V128Store64Lane               =  0x5B
    V128Load32Zero                =  0x5C
    V128Load64Zero                =  0x5D
    F32x4DemoteF64x2Zero          =  0x5E
    F64x2PromoteLowF32x4          =  0x5F
    I8x16Abs                      =  0x60
    I8x16Neg                      =  0x61
    I8x16Popcnt                   =  0x62
    I8x16AllTrue                  =  0x63
    I8x16Bitmask                  =  0x64
    I8x16NarrowI16x8S             =  0x65
    I8x16NarrowI16x8U             =  0x66
    F32x4Ceil                     =  0x67
    F32x4Floor                    =  0x68
    F32x4Trunc                    =  0x69
    F32x4Nearest                  =  0x6A
    I8x16Shl                      =  0x6B
    I8x16ShrS                     =  0x6C
    I8x16ShrU                     =  0x6D
    I8x16Add                      =  0x6E
    I8x16AddSatS                  =  0x6F
    I8x16AddSatU                  =  0x70
    I8x16Sub                      =  0x71
    I8x16SubSatS                  =  0x72
    I8x16SubSatU                  =  0x73
    F64x2Ceil                     =  0x74
    F64x2Floor                    =  0x75
    I8x16MinS                     =  0x76
    I8x16MinU                     =  0x77
    I8x16MaxS                     =  0x78
    I8x16MaxU                     =  0x79
    F64x2Trunc                    =  0x7A
    I8x16AvgrU                    =  0x7B
    I16x8ExtaddPairwiseI8x16S     =  0x7C
    I16x8ExtaddPairwiseI8x16U     =  0x7D
    I32x4ExtaddPairwiseI16x8S     =  0x7E
    I32x4ExtaddPairwiseI16x8U     =  0x7F
    I16x8Abs                      =  0x80
    I16x8Neg                      =  0x81
    I16x8Q15mulrSatS              =  0x82
    I16x8AllTrue                  =  0x83
    I16x8Bitmask                  =  0x84
    I16x8NarrowI32x4S             =  0x85
    I16x8NarrowI32x4U             =  0x86
    I16x8ExtendLowI8x16S          =  0x87
    I16x8ExtendHighI8x16S         =  0x88
    I16x8ExtendLowI8x16U          =  0x89
    I16x8ExtendHighI8x16U         =  0x8A
    I16x8Shl                      =  0x8B
    I16x8ShrS                     =  0x8C
    I16x8ShrU                     =  0x8D
    I16x8Add                      =  0x8E
    I16x8AddSatS                  =  0x8F
    I16x8AddSatU                  =  0x90
    I16x8Sub                      =  0x91
    I16x8SubSatS                  =  0x92
    I16x8SubSatU                  =  0x93
    F64x2Nearest                  =  0x94
    I16x8Mul                      =  0x95
    I16x8MinS                     =  0x96
    I16x8MinU                     =  0x97
    I16x8MaxS                     =  0x98
    I16x8MaxU                     =  0x99
    I16x8AvgrU                    =  0x9B
    I16x8ExtmulLowI8x16S          =  0x9C
    I16x8ExtmulHighI8x16S         =  0x9D
    I16x8ExtmulLowI8x16U          =  0x9E
    I16x8ExtmulHighI8x16U         =  0x9F
    I32x4Abs                      =  0xA0
    I32x4Neg                      =  0xA1
    I32x4AllTrue                  =  0xA3
    I32x4Bitmask                  =  0xA4
    I32x4ExtendLowI16x8S          =  0xA7
    I32x4ExtendHighI16x8S         =  0xA8
    I32x4ExtendLowI16x8U          =  0xA9
    I32x4ExtendHighI16x8U         =  0xAA
    I32x4Shl                      =  0xAB
    I32x4ShrS                     =  0xAC
    I32x4ShrU                     =  0xAD
    I32x4Add                      =  0xAE
    I32x4Sub                      =  0xB1
    I32x4Mul                      =  0xB5
    I32x4MinS                     =  0xB6
    I32x4MinU                     =  0xB7
    I32x4MaxS                     =  0xB8
    I32x4MaxU                     =  0xB9
    I32x4DotI16x8S                =  0xBA
    I32x4ExtmulLowI16x8S          =  0xBC
    I32x4ExtmulHighI16x8S         =  0xBD
    I32x4ExtmulLowI16x8U          =  0xBE
    I32x4ExtmulHighI16x8U         =  0xBF
    I64x2Abs                      =  0xC0
    I64x2Neg                      =  0xC1
    I64x2AllTrue                  =  0xC3
    I64x2Bitmask                  =  0xC4
    I64x2ExtendLowI32x4S          =  0xC7
    I64x2ExtendHighI32x4S         =  0xC8
    I64x2ExtendLowI32x4U          =  0xC9
    I64x2ExtendHighI32x4U         =  0xCA
    I64x2Shl                      =  0xCB
    I64x2ShrS                     =  0xCC
    I64x2ShrU                     =  0xCD
    I64x2Add                      =  0xCE
    I64x2Sub                      =  0xD1
    I64x2Mul                      =  0xD5
    I64x2Eq                       =  0xD6
    I64x2Ne                       =  0xD7
    I64x2LtS                      =  0xD8
    I64x2GtS                      =  0xD9
    I64x2LeS                      =  0xDA
    I64x2GeS                      =  0xDB
    I64x2ExtmulLowI32x4S          =  0xDC
    I64x2ExtmulHighI32x4S         =  0xDD
    I64x2ExtmulLowI32x4U          =  0xDE
    I64x2ExtmulHighI32x4U         =  0xDF
    F32x4Abs                      =  0xE0
    F32x4Neg                      =  0xE1
    F32x4Sqrt                     =  0xE3
    F32x4Add                      =  0xE4
    F32x4Sub                      =  0xE5
    F32x4Mul                      =  0xE6
    F32x4Div                      =  0xE7
    F32x4Min                      =  0xE8
    F32x4Max                      =  0xE9
    F32x4Pmin                     =  0xEA
    F32x4Pmax                     =  0xEB
    F64x2Abs                      =  0xEC
    F64x2Neg                      =  0xED
    F64x2Sqrt                     =  0xEF
    F64x2Add                      =  0xF0
    F64x2Sub                      =  0xF1
    F64x2Mul                      =  0xF2
    F64x2Div                      =  0xF3
    F64x2Min                      =  0xF4
    F64x2Max                      =  0xF5
    F64x2Pmin                     =  0xF6
    F64x2Pmax                     =  0xF7
    I32x4TruncSatF32x4S           =  0xF8
    I32x4TruncSatF32x4U           =  0xF9
    F32x4ConvertI32x4S            =  0xFA
    F32x4ConvertI32x4U            =  0xFB
    I32x4TruncSatF64x2SZero       =  0xFC
    I32x4TruncSatF64x2UZero       =  0xFD
    F64x2ConvertLowI32x4S         =  0xFE
    F64x2ConvertLowI32x4U         =  0xFF
    I8x16RelaxedSwizzle           = 0x100
    I32x4RelaxedTruncF32x4S       = 0x101
    I32x4RelaxedTruncF32x4U       = 0x102
    I32x4RelaxedTruncF64x2SZero   = 0x103
    I32x4RelaxedTruncF64x2UZero   = 0x104
    F32x4RelaxedMadd              = 0x105
    F32x4RelaxedNmadd             = 0x106
    F64x2RelaxedMadd              = 0x107
    F64x2RelaxedNmadd             = 0x108
    I8x16RelaxedLaneselect        = 0x109
    I16x8RelaxedLaneselect        = 0x10A
    I32x4RelaxedLaneselect        = 0x10B
    I64x2RelaxedLaneselect        = 0x10C
    F32x4RelaxedMin               = 0x10D
    F32x4RelaxedMax               = 0x10E
    F64x2RelaxedMin               = 0x10F
    F64x2RelaxedMax               = 0x110
    I16x8RelaxedQ15mulrS          = 0x111
    I16x8RelaxedDotI8x16I7x16S    = 0x112
    I32x4RelaxedDotI8x16I7x16AddS = 0x113

    # Text format name, for example `"i16x8.abs"`.
    def to_name : String
      SIMD_OPCODE_NAMES[self]
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : SimdOpcode?
      SIMD_OPCODE_NAMES_INDEX[name]?
    end

    # Number of bytes a load or store accesses, which is also its natural
    # alignment. `nil` for other instructions.
    def access_size : Int32?
      case self
      when .v128_load8_splat?, .v128_load8_lane?, .v128_store8_lane?                        then 1
      when .v128_load16_splat?, .v128_load16_lane?, .v128_store16_lane?                     then 2
      when .v128_load32_splat?, .v128_load32_lane?, .v128_store32_lane?, .v128_load32_zero? then 4
      when .v128_load64_splat?, .v128_load64_lane?, .v128_store64_lane?, .v128_load64_zero?,
           .v128_load8x8_s?, .v128_load8x8_u?, .v128_load16x4_s?, .v128_load16x4_u?,
           .v128_load32x2_s?, .v128_load32x2_u? then 8
      when .v128_load?, .v128_store? then 16
      end
    end

    # Whether the only immediates are those of a memory access.
    def mem_op? : Bool
      case self
      when .v128_load?, .v128_load8x8_s?, .v128_load8x8_u?,
           .v128_load16x4_s?, .v128_load16x4_u?, .v128_load32x2_s?, .v128_load32x2_u?,
           .v128_load8_splat?, .v128_load16_splat?, .v128_load32_splat?, .v128_load64_splat?,
           .v128_store?, .v128_load32_zero?, .v128_load64_zero?
        true
      else
        false
      end
    end

    # Whether the immediates are a memory access and a lane index.
    def mem_lane_op? : Bool
      case self
      when .v128_load8_lane?, .v128_load16_lane?, .v128_load32_lane?, .v128_load64_lane?,
           .v128_store8_lane?, .v128_store16_lane?, .v128_store32_lane?, .v128_store64_lane?
        true
      else
        false
      end
    end

    # Whether the only immediate is a lane index.
    def lane_op? : Bool
      case self
      when .i8x16_extract_lane_s?, .i8x16_extract_lane_u?, .i8x16_replace_lane?,
           .i16x8_extract_lane_s?, .i16x8_extract_lane_u?, .i16x8_replace_lane?,
           .i32x4_extract_lane?, .i32x4_replace_lane?,
           .i64x2_extract_lane?, .i64x2_replace_lane?,
           .f32x4_extract_lane?, .f32x4_replace_lane?,
           .f64x2_extract_lane?, .f64x2_replace_lane?
        true
      else
        false
      end
    end
  end

  private SIMD_OPCODE_NAMES = {
    SimdOpcode::V128Load                      => "v128.load",
    SimdOpcode::V128Load8x8S                  => "v128.load8x8_s",
    SimdOpcode::V128Load8x8U                  => "v128.load8x8_u",
    SimdOpcode::V128Load16x4S                 => "v128.load16x4_s",
    SimdOpcode::V128Load16x4U                 => "v128.load16x4_u",
    SimdOpcode::V128Load32x2S                 => "v128.load32x2_s",
    SimdOpcode::V128Load32x2U                 => "v128.load32x2_u",
    SimdOpcode::V128Load8Splat                => "v128.load8_splat",
    SimdOpcode::V128Load16Splat               => "v128.load16_splat",
    SimdOpcode::V128Load32Splat               => "v128.load32_splat",
    SimdOpcode::V128Load64Splat               => "v128.load64_splat",
    SimdOpcode::V128Store                     => "v128.store",
    SimdOpcode::V128Const                     => "v128.const",
    SimdOpcode::I8x16Shuffle                  => "i8x16.shuffle",
    SimdOpcode::I8x16Swizzle                  => "i8x16.swizzle",
    SimdOpcode::I8x16Splat                    => "i8x16.splat",
    SimdOpcode::I16x8Splat                    => "i16x8.splat",
    SimdOpcode::I32x4Splat                    => "i32x4.splat",
    SimdOpcode::I64x2Splat                    => "i64x2.splat",
    SimdOpcode::F32x4Splat                    => "f32x4.splat",
    SimdOpcode::F64x2Splat                    => "f64x2.splat",
    SimdOpcode::I8x16ExtractLaneS             => "i8x16.extract_lane_s",
    SimdOpcode::I8x16ExtractLaneU             => "i8x16.extract_lane_u",
    SimdOpcode::I8x16ReplaceLane              => "i8x16.replace_lane",
    SimdOpcode::I16x8ExtractLaneS             => "i16x8.extract_lane_s",
    SimdOpcode::I16x8ExtractLaneU             => "i16x8.extract_lane_u",
    SimdOpcode::I16x8ReplaceLane              => "i16x8.replace_lane",
    SimdOpcode::I32x4ExtractLane              => "i32x4.extract_lane",
    SimdOpcode::I32x4ReplaceLane              => "i32x4.replace_lane",
    SimdOpcode::I64x2ExtractLane              => "i64x2.extract_lane",
    SimdOpcode::I64x2ReplaceLane              => "i64x2.replace_lane",
    SimdOpcode::F32x4ExtractLane              => "f32x4.extract_lane",
    SimdOpcode::F32x4ReplaceLane              => "f32x4.replace_lane",
    SimdOpcode::F64x2ExtractLane              => "f64x2.extract_lane",
    SimdOpcode::F64x2ReplaceLane              => "f64x2.replace_lane",
    SimdOpcode::I8x16Eq                       => "i8x16.eq",
    SimdOpcode::I8x16Ne                       => "i8x16.ne",
    SimdOpcode::I8x16LtS                      => "i8x16.lt_s",
    SimdOpcode::I8x16LtU                      => "i8x16.lt_u",
    SimdOpcode::I8x16GtS                      => "i8x16.gt_s",
    SimdOpcode::I8x16GtU                      => "i8x16.gt_u",
    SimdOpcode::I8x16LeS                      => "i8x16.le_s",
    SimdOpcode::I8x16LeU                      => "i8x16.le_u",
    SimdOpcode::I8x16GeS                      => "i8x16.ge_s",
    SimdOpcode::I8x16GeU                      => "i8x16.ge_u",
    SimdOpcode::I16x8Eq                       => "i16x8.eq",
    SimdOpcode::I16x8Ne                       => "i16x8.ne",
    SimdOpcode::I16x8LtS                      => "i16x8.lt_s",
    SimdOpcode::I16x8LtU                      => "i16x8.lt_u",
    SimdOpcode::I16x8GtS                      => "i16x8.gt_s",
    SimdOpcode::I16x8GtU                      => "i16x8.gt_u",
    SimdOpcode::I16x8LeS                      => "i16x8.le_s",
    SimdOpcode::I16x8LeU                      => "i16x8.le_u",
    SimdOpcode::I16x8GeS                      => "i16x8.ge_s",
    SimdOpcode::I16x8GeU                      => "i16x8.ge_u",
    SimdOpcode::I32x4Eq                       => "i32x4.eq",
    SimdOpcode::I32x4Ne                       => "i32x4.ne",
    SimdOpcode::I32x4LtS                      => "i32x4.lt_s",
    SimdOpcode::I32x4LtU                      => "i32x4.lt_u",
    SimdOpcode::I32x4GtS                      => "i32x4.gt_s",
    SimdOpcode::I32x4GtU                      => "i32x4.gt_u",
    SimdOpcode::I32x4LeS                      => "i32x4.le_s",
    SimdOpcode::I32x4LeU                      => "i32x4.le_u",
    SimdOpcode::I32x4GeS                      => "i32x4.ge_s",
    SimdOpcode::I32x4GeU                      => "i32x4.ge_u",
    SimdOpcode::F32x4Eq                       => "f32x4.eq",
    SimdOpcode::F32x4Ne                       => "f32x4.ne",
    SimdOpcode::F32x4Lt                       => "f32x4.lt",
    SimdOpcode::F32x4Gt                       => "f32x4.gt",
    SimdOpcode::F32x4Le                       => "f32x4.le",
    SimdOpcode::F32x4Ge                       => "f32x4.ge",
    SimdOpcode::F64x2Eq                       => "f64x2.eq",
    SimdOpcode::F64x2Ne                       => "f64x2.ne",
    SimdOpcode::F64x2Lt                       => "f64x2.lt",
    SimdOpcode::F64x2Gt                       => "f64x2.gt",
    SimdOpcode::F64x2Le                       => "f64x2.le",
    SimdOpcode::F64x2Ge                       => "f64x2.ge",
    SimdOpcode::V128Not                       => "v128.not",
    SimdOpcode::V128And                       => "v128.and",
    SimdOpcode::V128Andnot                    => "v128.andnot",
    SimdOpcode::V128Or                        => "v128.or",
    SimdOpcode::V128Xor                       => "v128.xor",
    SimdOpcode::V128Bitselect                 => "v128.bitselect",
    SimdOpcode::V128AnyTrue                   => "v128.any_true",
    SimdOpcode::V128Load8Lane                 => "v128.load8_lane",
    SimdOpcode::V128Load16Lane                => "v128.load16_lane",
    SimdOpcode::V128Load32Lane                => "v128.load32_lane",
    SimdOpcode::V128Load64Lane                => "v128.load64_lane",
    SimdOpcode::V128Store8Lane                => "v128.store8_lane",
    SimdOpcode::V128Store16Lane               => "v128.store16_lane",
    SimdOpcode::V128Store32Lane               => "v128.store32_lane",
    SimdOpcode::V128Store64Lane               => "v128.store64_lane",
    SimdOpcode::V128Load32Zero                => "v128.load32_zero",
    SimdOpcode::V128Load64Zero                => "v128.load64_zero",
    SimdOpcode::F32x4DemoteF64x2Zero          => "f32x4.demote_f64x2_zero",
    SimdOpcode::F64x2PromoteLowF32x4          => "f64x2.promote_low_f32x4",
    SimdOpcode::I8x16Abs                      => "i8x16.abs",
    SimdOpcode::I8x16Neg                      => "i8x16.neg",
    SimdOpcode::I8x16Popcnt                   => "i8x16.popcnt",
    SimdOpcode::I8x16AllTrue                  => "i8x16.all_true",
    SimdOpcode::I8x16Bitmask                  => "i8x16.bitmask",
    SimdOpcode::I8x16NarrowI16x8S             => "i8x16.narrow_i16x8_s",
    SimdOpcode::I8x16NarrowI16x8U             => "i8x16.narrow_i16x8_u",
    SimdOpcode::F32x4Ceil                     => "f32x4.ceil",
    SimdOpcode::F32x4Floor                    => "f32x4.floor",
    SimdOpcode::F32x4Trunc                    => "f32x4.trunc",
    SimdOpcode::F32x4Nearest                  => "f32x4.nearest",
    SimdOpcode::I8x16Shl                      => "i8x16.shl",
    SimdOpcode::I8x16ShrS                     => "i8x16.shr_s",
    SimdOpcode::I8x16ShrU                     => "i8x16.shr_u",
    SimdOpcode::I8x16Add                      => "i8x16.add",
    SimdOpcode::I8x16AddSatS                  => "i8x16.add_sat_s",
    SimdOpcode::I8x16AddSatU                  => "i8x16.add_sat_u",
    SimdOpcode::I8x16Sub                      => "i8x16.sub",
    SimdOpcode::I8x16SubSatS                  => "i8x16.sub_sat_s",
    SimdOpcode::I8x16SubSatU                  => "i8x16.sub_sat_u",
    SimdOpcode::F64x2Ceil                     => "f64x2.ceil",
    SimdOpcode::F64x2Floor                    => "f64x2.floor",
    SimdOpcode::I8x16MinS                     => "i8x16.min_s",
    SimdOpcode::I8x16MinU                     => "i8x16.min_u",
    SimdOpcode::I8x16MaxS                     => "i8x16.max_s",
    SimdOpcode::I8x16MaxU                     => "i8x16.max_u",
    SimdOpcode::F64x2Trunc                    => "f64x2.trunc",
    SimdOpcode::I8x16AvgrU                    => "i8x16.avgr_u",
    SimdOpcode::I16x8ExtaddPairwiseI8x16S     => "i16x8.extadd_pairwise_i8x16_s",
    SimdOpcode::I16x8ExtaddPairwiseI8x16U     => "i16x8.extadd_pairwise_i8x16_u",
    SimdOpcode::I32x4ExtaddPairwiseI16x8S     => "i32x4.extadd_pairwise_i16x8_s",
    SimdOpcode::I32x4ExtaddPairwiseI16x8U     => "i32x4.extadd_pairwise_i16x8_u",
    SimdOpcode::I16x8Abs                      => "i16x8.abs",
    SimdOpcode::I16x8Neg                      => "i16x8.neg",
    SimdOpcode::I16x8Q15mulrSatS              => "i16x8.q15mulr_sat_s",
    SimdOpcode::I16x8AllTrue                  => "i16x8.all_true",
    SimdOpcode::I16x8Bitmask                  => "i16x8.bitmask",
    SimdOpcode::I16x8NarrowI32x4S             => "i16x8.narrow_i32x4_s",
    SimdOpcode::I16x8NarrowI32x4U             => "i16x8.narrow_i32x4_u",
    SimdOpcode::I16x8ExtendLowI8x16S          => "i16x8.extend_low_i8x16_s",
    SimdOpcode::I16x8ExtendHighI8x16S         => "i16x8.extend_high_i8x16_s",
    SimdOpcode::I16x8ExtendLowI8x16U          => "i16x8.extend_low_i8x16_u",
    SimdOpcode::I16x8ExtendHighI8x16U         => "i16x8.extend_high_i8x16_u",
    SimdOpcode::I16x8Shl                      => "i16x8.shl",
    SimdOpcode::I16x8ShrS                     => "i16x8.shr_s",
    SimdOpcode::I16x8ShrU                     => "i16x8.shr_u",
    SimdOpcode::I16x8Add                      => "i16x8.add",
    SimdOpcode::I16x8AddSatS                  => "i16x8.add_sat_s",
    SimdOpcode::I16x8AddSatU                  => "i16x8.add_sat_u",
    SimdOpcode::I16x8Sub                      => "i16x8.sub",
    SimdOpcode::I16x8SubSatS                  => "i16x8.sub_sat_s",
    SimdOpcode::I16x8SubSatU                  => "i16x8.sub_sat_u",
    SimdOpcode::F64x2Nearest                  => "f64x2.nearest",
    SimdOpcode::I16x8Mul                      => "i16x8.mul",
    SimdOpcode::I16x8MinS                     => "i16x8.min_s",
    SimdOpcode::I16x8MinU                     => "i16x8.min_u",
    SimdOpcode::I16x8MaxS                     => "i16x8.max_s",
    SimdOpcode::I16x8MaxU                     => "i16x8.max_u",
    SimdOpcode::I16x8AvgrU                    => "i16x8.avgr_u",
    SimdOpcode::I16x8ExtmulLowI8x16S          => "i16x8.extmul_low_i8x16_s",
    SimdOpcode::I16x8ExtmulHighI8x16S         => "i16x8.extmul_high_i8x16_s",
    SimdOpcode::I16x8ExtmulLowI8x16U          => "i16x8.extmul_low_i8x16_u",
    SimdOpcode::I16x8ExtmulHighI8x16U         => "i16x8.extmul_high_i8x16_u",
    SimdOpcode::I32x4Abs                      => "i32x4.abs",
    SimdOpcode::I32x4Neg                      => "i32x4.neg",
    SimdOpcode::I32x4AllTrue                  => "i32x4.all_true",
    SimdOpcode::I32x4Bitmask                  => "i32x4.bitmask",
    SimdOpcode::I32x4ExtendLowI16x8S          => "i32x4.extend_low_i16x8_s",
    SimdOpcode::I32x4ExtendHighI16x8S         => "i32x4.extend_high_i16x8_s",
    SimdOpcode::I32x4ExtendLowI16x8U          => "i32x4.extend_low_i16x8_u",
    SimdOpcode::I32x4ExtendHighI16x8U         => "i32x4.extend_high_i16x8_u",
    SimdOpcode::I32x4Shl                      => "i32x4.shl",
    SimdOpcode::I32x4ShrS                     => "i32x4.shr_s",
    SimdOpcode::I32x4ShrU                     => "i32x4.shr_u",
    SimdOpcode::I32x4Add                      => "i32x4.add",
    SimdOpcode::I32x4Sub                      => "i32x4.sub",
    SimdOpcode::I32x4Mul                      => "i32x4.mul",
    SimdOpcode::I32x4MinS                     => "i32x4.min_s",
    SimdOpcode::I32x4MinU                     => "i32x4.min_u",
    SimdOpcode::I32x4MaxS                     => "i32x4.max_s",
    SimdOpcode::I32x4MaxU                     => "i32x4.max_u",
    SimdOpcode::I32x4DotI16x8S                => "i32x4.dot_i16x8_s",
    SimdOpcode::I32x4ExtmulLowI16x8S          => "i32x4.extmul_low_i16x8_s",
    SimdOpcode::I32x4ExtmulHighI16x8S         => "i32x4.extmul_high_i16x8_s",
    SimdOpcode::I32x4ExtmulLowI16x8U          => "i32x4.extmul_low_i16x8_u",
    SimdOpcode::I32x4ExtmulHighI16x8U         => "i32x4.extmul_high_i16x8_u",
    SimdOpcode::I64x2Abs                      => "i64x2.abs",
    SimdOpcode::I64x2Neg                      => "i64x2.neg",
    SimdOpcode::I64x2AllTrue                  => "i64x2.all_true",
    SimdOpcode::I64x2Bitmask                  => "i64x2.bitmask",
    SimdOpcode::I64x2ExtendLowI32x4S          => "i64x2.extend_low_i32x4_s",
    SimdOpcode::I64x2ExtendHighI32x4S         => "i64x2.extend_high_i32x4_s",
    SimdOpcode::I64x2ExtendLowI32x4U          => "i64x2.extend_low_i32x4_u",
    SimdOpcode::I64x2ExtendHighI32x4U         => "i64x2.extend_high_i32x4_u",
    SimdOpcode::I64x2Shl                      => "i64x2.shl",
    SimdOpcode::I64x2ShrS                     => "i64x2.shr_s",
    SimdOpcode::I64x2ShrU                     => "i64x2.shr_u",
    SimdOpcode::I64x2Add                      => "i64x2.add",
    SimdOpcode::I64x2Sub                      => "i64x2.sub",
    SimdOpcode::I64x2Mul                      => "i64x2.mul",
    SimdOpcode::I64x2Eq                       => "i64x2.eq",
    SimdOpcode::I64x2Ne                       => "i64x2.ne",
    SimdOpcode::I64x2LtS                      => "i64x2.lt_s",
    SimdOpcode::I64x2GtS                      => "i64x2.gt_s",
    SimdOpcode::I64x2LeS                      => "i64x2.le_s",
    SimdOpcode::I64x2GeS                      => "i64x2.ge_s",
    SimdOpcode::I64x2ExtmulLowI32x4S          => "i64x2.extmul_low_i32x4_s",
    SimdOpcode::I64x2ExtmulHighI32x4S         => "i64x2.extmul_high_i32x4_s",
    SimdOpcode::I64x2ExtmulLowI32x4U          => "i64x2.extmul_low_i32x4_u",
    SimdOpcode::I64x2ExtmulHighI32x4U         => "i64x2.extmul_high_i32x4_u",
    SimdOpcode::F32x4Abs                      => "f32x4.abs",
    SimdOpcode::F32x4Neg                      => "f32x4.neg",
    SimdOpcode::F32x4Sqrt                     => "f32x4.sqrt",
    SimdOpcode::F32x4Add                      => "f32x4.add",
    SimdOpcode::F32x4Sub                      => "f32x4.sub",
    SimdOpcode::F32x4Mul                      => "f32x4.mul",
    SimdOpcode::F32x4Div                      => "f32x4.div",
    SimdOpcode::F32x4Min                      => "f32x4.min",
    SimdOpcode::F32x4Max                      => "f32x4.max",
    SimdOpcode::F32x4Pmin                     => "f32x4.pmin",
    SimdOpcode::F32x4Pmax                     => "f32x4.pmax",
    SimdOpcode::F64x2Abs                      => "f64x2.abs",
    SimdOpcode::F64x2Neg                      => "f64x2.neg",
    SimdOpcode::F64x2Sqrt                     => "f64x2.sqrt",
    SimdOpcode::F64x2Add                      => "f64x2.add",
    SimdOpcode::F64x2Sub                      => "f64x2.sub",
    SimdOpcode::F64x2Mul                      => "f64x2.mul",
    SimdOpcode::F64x2Div                      => "f64x2.div",
    SimdOpcode::F64x2Min                      => "f64x2.min",
    SimdOpcode::F64x2Max                      => "f64x2.max",
    SimdOpcode::F64x2Pmin                     => "f64x2.pmin",
    SimdOpcode::F64x2Pmax                     => "f64x2.pmax",
    SimdOpcode::I32x4TruncSatF32x4S           => "i32x4.trunc_sat_f32x4_s",
    SimdOpcode::I32x4TruncSatF32x4U           => "i32x4.trunc_sat_f32x4_u",
    SimdOpcode::F32x4ConvertI32x4S            => "f32x4.convert_i32x4_s",
    SimdOpcode::F32x4ConvertI32x4U            => "f32x4.convert_i32x4_u",
    SimdOpcode::I32x4TruncSatF64x2SZero       => "i32x4.trunc_sat_f64x2_s_zero",
    SimdOpcode::I32x4TruncSatF64x2UZero       => "i32x4.trunc_sat_f64x2_u_zero",
    SimdOpcode::F64x2ConvertLowI32x4S         => "f64x2.convert_low_i32x4_s",
    SimdOpcode::F64x2ConvertLowI32x4U         => "f64x2.convert_low_i32x4_u",
    SimdOpcode::I8x16RelaxedSwizzle           => "i8x16.relaxed_swizzle",
    SimdOpcode::I32x4RelaxedTruncF32x4S       => "i32x4.relaxed_trunc_f32x4_s",
    SimdOpcode::I32x4RelaxedTruncF32x4U       => "i32x4.relaxed_trunc_f32x4_u",
    SimdOpcode::I32x4RelaxedTruncF64x2SZero   => "i32x4.relaxed_trunc_f64x2_s_zero",
    SimdOpcode::I32x4RelaxedTruncF64x2UZero   => "i32x4.relaxed_trunc_f64x2_u_zero",
    SimdOpcode::F32x4RelaxedMadd              => "f32x4.relaxed_madd",
    SimdOpcode::F32x4RelaxedNmadd             => "f32x4.relaxed_nmadd",
    SimdOpcode::F64x2RelaxedMadd              => "f64x2.relaxed_madd",
    SimdOpcode::F64x2RelaxedNmadd             => "f64x2.relaxed_nmadd",
    SimdOpcode::I8x16RelaxedLaneselect        => "i8x16.relaxed_laneselect",
    SimdOpcode::I16x8RelaxedLaneselect        => "i16x8.relaxed_laneselect",
    SimdOpcode::I32x4RelaxedLaneselect        => "i32x4.relaxed_laneselect",
    SimdOpcode::I64x2RelaxedLaneselect        => "i64x2.relaxed_laneselect",
    SimdOpcode::F32x4RelaxedMin               => "f32x4.relaxed_min",
    SimdOpcode::F32x4RelaxedMax               => "f32x4.relaxed_max",
    SimdOpcode::F64x2RelaxedMin               => "f64x2.relaxed_min",
    SimdOpcode::F64x2RelaxedMax               => "f64x2.relaxed_max",
    SimdOpcode::I16x8RelaxedQ15mulrS          => "i16x8.relaxed_q15mulr_s",
    SimdOpcode::I16x8RelaxedDotI8x16I7x16S    => "i16x8.relaxed_dot_i8x16_i7x16_s",
    SimdOpcode::I32x4RelaxedDotI8x16I7x16AddS => "i32x4.relaxed_dot_i8x16_i7x16_add_s",
  }

  private SIMD_OPCODE_NAMES_INDEX = SIMD_OPCODE_NAMES.to_a.reverse!.to_h { |opcode, name| {name, opcode} }
end
