# WebAssembly 128-bit SIMD and Relaxed SIMD AST instruction definitions.
#
# Reopens `Awsm::AST` to define `SimdOpcode` and concrete `Instruction`
# subclasses for `0xFD`-prefixed SIMD operations.
#
# ```
# inst = Awsm::AST::SimdInstruction.new(Awsm::AST::SimdOpcode::I32x4Add)
# inst.simd_opcode.to_name # => "i32x4.add"
# ```
module Awsm::AST
  # 0xFD-prefixed SIMD (Wasm 2.0) and Relaxed SIMD (Wasm 3.0) opcodes.
  #
  # Represents 128-bit vector (`v128`) memory, lane, bitwise, comparison,
  # arithmetic, conversion, and relaxed SIMD operations.
  #
  # ```
  # op = Awsm::AST::SimdOpcode.from_name("i32x4.add")
  # op.try(&.to_name) # => "i32x4.add"
  # ```
  enum SimdOpcode : UInt32
    # Memory load/store
    V128Load          = 0x00
    V128Load8x8S      = 0x01
    V128Load8x8U      = 0x02
    V128Load16x4S     = 0x03
    V128Load16x4U     = 0x04
    V128Load32x2S     = 0x05
    V128Load32x2U     = 0x06
    V128Load8Splat    = 0x07
    V128Load16Splat   = 0x08
    V128Load32Splat   = 0x09
    V128Load64Splat   = 0x0A
    V128Store         = 0x0B
    V128Const         = 0x0C
    I8x16Shuffle      = 0x0D
    I8x16Swizzle      = 0x0E
    I8x16Splat        = 0x0F
    I16x8Splat        = 0x10
    I32x4Splat        = 0x11
    I64x2Splat        = 0x12
    F32x4Splat        = 0x13
    F64x2Splat        = 0x14
    I8x16ExtractLaneS = 0x15
    I8x16ExtractLaneU = 0x16
    I8x16ReplaceLane  = 0x17
    I16x8ExtractLaneS = 0x18
    I16x8ExtractLaneU = 0x19
    I16x8ReplaceLane  = 0x1A
    I32x4ExtractLane  = 0x1B
    I32x4ReplaceLane  = 0x1C
    I64x2ExtractLane  = 0x1D
    I64x2ReplaceLane  = 0x1E
    F32x4ExtractLane  = 0x1F
    F32x4ReplaceLane  = 0x20
    F64x2ExtractLane  = 0x21
    F64x2ReplaceLane  = 0x22

    # i8x16 comparisons
    I8x16Eq  = 0x23
    I8x16Ne  = 0x24
    I8x16LtS = 0x25
    I8x16LtU = 0x26
    I8x16GtS = 0x27
    I8x16GtU = 0x28
    I8x16LeS = 0x29
    I8x16LeU = 0x2A
    I8x16GeS = 0x2B
    I8x16GeU = 0x2C

    # i16x8 comparisons
    I16x8Eq  = 0x2D
    I16x8Ne  = 0x2E
    I16x8LtS = 0x2F
    I16x8LtU = 0x30
    I16x8GtS = 0x31
    I16x8GtU = 0x32
    I16x8LeS = 0x33
    I16x8LeU = 0x34
    I16x8GeS = 0x35
    I16x8GeU = 0x36

    # i32x4 comparisons
    I32x4Eq  = 0x37
    I32x4Ne  = 0x38
    I32x4LtS = 0x39
    I32x4LtU = 0x3A
    I32x4GtS = 0x3B
    I32x4GtU = 0x3C
    I32x4LeS = 0x3D
    I32x4LeU = 0x3E
    I32x4GeS = 0x3F
    I32x4GeU = 0x40

    # f32x4 comparisons
    F32x4Eq = 0x41
    F32x4Ne = 0x42
    F32x4Lt = 0x43
    F32x4Gt = 0x44
    F32x4Le = 0x45
    F32x4Ge = 0x46

    # f64x2 comparisons
    F64x2Eq = 0x47
    F64x2Ne = 0x48
    F64x2Lt = 0x49
    F64x2Gt = 0x4A
    F64x2Le = 0x4B
    F64x2Ge = 0x4C

    # v128 bitwise
    V128Not       = 0x4D
    V128And       = 0x4E
    V128Andnot    = 0x4F
    V128Or        = 0x50
    V128Xor       = 0x51
    V128Bitselect = 0x52
    V128AnyTrue   = 0x53

    # Lane loads/stores + zero-extending loads
    V128Load8Lane   = 0x54
    V128Load16Lane  = 0x55
    V128Load32Lane  = 0x56
    V128Load64Lane  = 0x57
    V128Store8Lane  = 0x58
    V128Store16Lane = 0x59
    V128Store32Lane = 0x5A
    V128Store64Lane = 0x5B
    V128Load32Zero  = 0x5C
    V128Load64Zero  = 0x5D

    # f32x4 / f64x2 conversions
    F32x4DemoteF64x2Zero = 0x5E
    F64x2PromoteLowF32x4 = 0x5F

    # i8x16 ops
    I8x16Abs          = 0x60
    I8x16Neg          = 0x61
    I8x16Popcnt       = 0x62
    I8x16AllTrue      = 0x63
    I8x16Bitmask      = 0x64
    I8x16NarrowI16x8S = 0x65
    I8x16NarrowI16x8U = 0x66
    F32x4Ceil         = 0x67
    F32x4Floor        = 0x68
    F32x4Trunc        = 0x69
    F32x4Nearest      = 0x6A
    I8x16Shl          = 0x6B
    I8x16ShrS         = 0x6C
    I8x16ShrU         = 0x6D
    I8x16Add          = 0x6E
    I8x16AddSatS      = 0x6F
    I8x16AddSatU      = 0x70
    I8x16Sub          = 0x71
    I8x16SubSatS      = 0x72
    I8x16SubSatU      = 0x73
    F64x2Ceil         = 0x74
    F64x2Floor        = 0x75
    I8x16MinS         = 0x76
    I8x16MinU         = 0x77
    I8x16MaxS         = 0x78
    I8x16MaxU         = 0x79
    F64x2Trunc        = 0x7A
    I8x16AvgrU        = 0x7B

    # extadd_pairwise
    I16x8ExtaddPairwiseI8x16S = 0x7C
    I16x8ExtaddPairwiseI8x16U = 0x7D
    I32x4ExtaddPairwiseI16x8S = 0x7E
    I32x4ExtaddPairwiseI16x8U = 0x7F

    # i16x8 ops
    I16x8Abs              = 0x80
    I16x8Neg              = 0x81
    I16x8Q15mulrSatS      = 0x82
    I16x8AllTrue          = 0x83
    I16x8Bitmask          = 0x84
    I16x8NarrowI32x4S     = 0x85
    I16x8NarrowI32x4U     = 0x86
    I16x8ExtendLowI8x16S  = 0x87
    I16x8ExtendHighI8x16S = 0x88
    I16x8ExtendLowI8x16U  = 0x89
    I16x8ExtendHighI8x16U = 0x8A
    I16x8Shl              = 0x8B
    I16x8ShrS             = 0x8C
    I16x8ShrU             = 0x8D
    I16x8Add              = 0x8E
    I16x8AddSatS          = 0x8F
    I16x8AddSatU          = 0x90
    I16x8Sub              = 0x91
    I16x8SubSatS          = 0x92
    I16x8SubSatU          = 0x93
    F64x2Nearest          = 0x94
    I16x8Mul              = 0x95
    I16x8MinS             = 0x96
    I16x8MinU             = 0x97
    I16x8MaxS             = 0x98
    I16x8MaxU             = 0x99
    I16x8AvgrU            = 0x9B
    I16x8ExtmulLowI8x16S  = 0x9C
    I16x8ExtmulHighI8x16S = 0x9D
    I16x8ExtmulLowI8x16U  = 0x9E
    I16x8ExtmulHighI8x16U = 0x9F

    # i32x4 ops
    I32x4Abs              = 0xA0
    I32x4Neg              = 0xA1
    I32x4AllTrue          = 0xA3
    I32x4Bitmask          = 0xA4
    I32x4ExtendLowI16x8S  = 0xA7
    I32x4ExtendHighI16x8S = 0xA8
    I32x4ExtendLowI16x8U  = 0xA9
    I32x4ExtendHighI16x8U = 0xAA
    I32x4Shl              = 0xAB
    I32x4ShrS             = 0xAC
    I32x4ShrU             = 0xAD
    I32x4Add              = 0xAE
    I32x4Sub              = 0xB1
    I32x4Mul              = 0xB5
    I32x4MinS             = 0xB6
    I32x4MinU             = 0xB7
    I32x4MaxS             = 0xB8
    I32x4MaxU             = 0xB9
    I32x4DotI16x8S        = 0xBA
    I32x4ExtmulLowI16x8S  = 0xBC
    I32x4ExtmulHighI16x8S = 0xBD
    I32x4ExtmulLowI16x8U  = 0xBE
    I32x4ExtmulHighI16x8U = 0xBF

    # i64x2 ops
    I64x2Abs              = 0xC0
    I64x2Neg              = 0xC1
    I64x2AllTrue          = 0xC3
    I64x2Bitmask          = 0xC4
    I64x2ExtendLowI32x4S  = 0xC7
    I64x2ExtendHighI32x4S = 0xC8
    I64x2ExtendLowI32x4U  = 0xC9
    I64x2ExtendHighI32x4U = 0xCA
    I64x2Shl              = 0xCB
    I64x2ShrS             = 0xCC
    I64x2ShrU             = 0xCD
    I64x2Add              = 0xCE
    I64x2Sub              = 0xD1
    I64x2Mul              = 0xD5
    I64x2Eq               = 0xD6
    I64x2Ne               = 0xD7
    I64x2LtS              = 0xD8
    I64x2GtS              = 0xD9
    I64x2LeS              = 0xDA
    I64x2GeS              = 0xDB
    I64x2ExtmulLowI32x4S  = 0xDC
    I64x2ExtmulHighI32x4S = 0xDD
    I64x2ExtmulLowI32x4U  = 0xDE
    I64x2ExtmulHighI32x4U = 0xDF

    # f32x4 ops
    F32x4Abs  = 0xE0
    F32x4Neg  = 0xE1
    F32x4Sqrt = 0xE3
    F32x4Add  = 0xE4
    F32x4Sub  = 0xE5
    F32x4Mul  = 0xE6
    F32x4Div  = 0xE7
    F32x4Min  = 0xE8
    F32x4Max  = 0xE9
    F32x4Pmin = 0xEA
    F32x4Pmax = 0xEB

    # f64x2 ops
    F64x2Abs  = 0xEC
    F64x2Neg  = 0xED
    F64x2Sqrt = 0xEF
    F64x2Add  = 0xF0
    F64x2Sub  = 0xF1
    F64x2Mul  = 0xF2
    F64x2Div  = 0xF3
    F64x2Min  = 0xF4
    F64x2Max  = 0xF5
    F64x2Pmin = 0xF6
    F64x2Pmax = 0xF7

    # Conversions
    I32x4TruncSatF32x4S     = 0xF8
    I32x4TruncSatF32x4U     = 0xF9
    F32x4ConvertI32x4S      = 0xFA
    F32x4ConvertI32x4U      = 0xFB
    I32x4TruncSatF64x2SZero = 0xFC
    I32x4TruncSatF64x2UZero = 0xFD
    F64x2ConvertLowI32x4S   = 0xFE
    F64x2ConvertLowI32x4U   = 0xFF

    # Relaxed SIMD (Wasm 3.0)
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

    # Parses a WAT text format name into a `SimdOpcode`.
    #
    # Returns the matching `SimdOpcode`, or `nil` if *name* is not recognized.
    #
    # - *name* : WAT instruction mnemonic (e.g., `"i32x4.add"`)
    #
    # ```
    # Awsm::AST::SimdOpcode.from_name("v128.and") # => Awsm::AST::SimdOpcode::V128And
    # Awsm::AST::SimdOpcode.from_name("unknown")  # => nil
    # ```
    def self.from_name(name : String) : SimdOpcode?
      SIMD_NAME_TO_OPCODE[name]?
    end

    # Converts this SIMD opcode to its WebAssembly Text (WAT) format name.
    #
    # Returns the WAT mnemonic string, or `"simd_0x<hex>"` if unmapped.
    #
    # ```
    # Awsm::AST::SimdOpcode::I32x4Add.to_name # => "i32x4.add"
    # ```
    def to_name : String
      SIMD_OPCODE_TO_NAME[self]? || "simd_0x#{value.to_s(16)}"
    end

    # Returns `true` if this opcode is a SIMD memory load or store operation
    # taking a `MemArg` immediate (excluding lane load/store ops).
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

    # Returns `true` if this opcode is a SIMD memory lane load or store
    # operation taking both a `MemArg` and a lane index immediate.
    def mem_lane_op? : Bool
      case self
      when .v128_load8_lane?, .v128_load16_lane?, .v128_load32_lane?, .v128_load64_lane?,
           .v128_store8_lane?, .v128_store16_lane?, .v128_store32_lane?, .v128_store64_lane?
        true
      else
        false
      end
    end

    # Returns `true` if this opcode is a lane extraction or replacement
    # operation taking a single lane index immediate.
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

  SIMD_NAME_TO_OPCODE = {
    "v128.load"                     => SimdOpcode::V128Load,
    "v128.load8x8_s"                => SimdOpcode::V128Load8x8S,
    "v128.load8x8_u"                => SimdOpcode::V128Load8x8U,
    "v128.load16x4_s"               => SimdOpcode::V128Load16x4S,
    "v128.load16x4_u"               => SimdOpcode::V128Load16x4U,
    "v128.load32x2_s"               => SimdOpcode::V128Load32x2S,
    "v128.load32x2_u"               => SimdOpcode::V128Load32x2U,
    "v128.load8_splat"              => SimdOpcode::V128Load8Splat,
    "v128.load16_splat"             => SimdOpcode::V128Load16Splat,
    "v128.load32_splat"             => SimdOpcode::V128Load32Splat,
    "v128.load64_splat"             => SimdOpcode::V128Load64Splat,
    "v128.store"                    => SimdOpcode::V128Store,
    "v128.const"                    => SimdOpcode::V128Const,
    "i8x16.shuffle"                 => SimdOpcode::I8x16Shuffle,
    "i8x16.swizzle"                 => SimdOpcode::I8x16Swizzle,
    "i8x16.splat"                   => SimdOpcode::I8x16Splat,
    "i16x8.splat"                   => SimdOpcode::I16x8Splat,
    "i32x4.splat"                   => SimdOpcode::I32x4Splat,
    "i64x2.splat"                   => SimdOpcode::I64x2Splat,
    "f32x4.splat"                   => SimdOpcode::F32x4Splat,
    "f64x2.splat"                   => SimdOpcode::F64x2Splat,
    "i8x16.extract_lane_s"          => SimdOpcode::I8x16ExtractLaneS,
    "i8x16.extract_lane_u"          => SimdOpcode::I8x16ExtractLaneU,
    "i8x16.replace_lane"            => SimdOpcode::I8x16ReplaceLane,
    "i16x8.extract_lane_s"          => SimdOpcode::I16x8ExtractLaneS,
    "i16x8.extract_lane_u"          => SimdOpcode::I16x8ExtractLaneU,
    "i16x8.replace_lane"            => SimdOpcode::I16x8ReplaceLane,
    "i32x4.extract_lane"            => SimdOpcode::I32x4ExtractLane,
    "i32x4.replace_lane"            => SimdOpcode::I32x4ReplaceLane,
    "i64x2.extract_lane"            => SimdOpcode::I64x2ExtractLane,
    "i64x2.replace_lane"            => SimdOpcode::I64x2ReplaceLane,
    "f32x4.extract_lane"            => SimdOpcode::F32x4ExtractLane,
    "f32x4.replace_lane"            => SimdOpcode::F32x4ReplaceLane,
    "f64x2.extract_lane"            => SimdOpcode::F64x2ExtractLane,
    "f64x2.replace_lane"            => SimdOpcode::F64x2ReplaceLane,
    "i8x16.eq"                      => SimdOpcode::I8x16Eq,
    "i8x16.ne"                      => SimdOpcode::I8x16Ne,
    "i8x16.lt_s"                    => SimdOpcode::I8x16LtS,
    "i8x16.lt_u"                    => SimdOpcode::I8x16LtU,
    "i8x16.gt_s"                    => SimdOpcode::I8x16GtS,
    "i8x16.gt_u"                    => SimdOpcode::I8x16GtU,
    "i8x16.le_s"                    => SimdOpcode::I8x16LeS,
    "i8x16.le_u"                    => SimdOpcode::I8x16LeU,
    "i8x16.ge_s"                    => SimdOpcode::I8x16GeS,
    "i8x16.ge_u"                    => SimdOpcode::I8x16GeU,
    "i16x8.eq"                      => SimdOpcode::I16x8Eq,
    "i16x8.ne"                      => SimdOpcode::I16x8Ne,
    "i16x8.lt_s"                    => SimdOpcode::I16x8LtS,
    "i16x8.lt_u"                    => SimdOpcode::I16x8LtU,
    "i16x8.gt_s"                    => SimdOpcode::I16x8GtS,
    "i16x8.gt_u"                    => SimdOpcode::I16x8GtU,
    "i16x8.le_s"                    => SimdOpcode::I16x8LeS,
    "i16x8.le_u"                    => SimdOpcode::I16x8LeU,
    "i16x8.ge_s"                    => SimdOpcode::I16x8GeS,
    "i16x8.ge_u"                    => SimdOpcode::I16x8GeU,
    "i32x4.eq"                      => SimdOpcode::I32x4Eq,
    "i32x4.ne"                      => SimdOpcode::I32x4Ne,
    "i32x4.lt_s"                    => SimdOpcode::I32x4LtS,
    "i32x4.lt_u"                    => SimdOpcode::I32x4LtU,
    "i32x4.gt_s"                    => SimdOpcode::I32x4GtS,
    "i32x4.gt_u"                    => SimdOpcode::I32x4GtU,
    "i32x4.le_s"                    => SimdOpcode::I32x4LeS,
    "i32x4.le_u"                    => SimdOpcode::I32x4LeU,
    "i32x4.ge_s"                    => SimdOpcode::I32x4GeS,
    "i32x4.ge_u"                    => SimdOpcode::I32x4GeU,
    "f32x4.eq"                      => SimdOpcode::F32x4Eq,
    "f32x4.ne"                      => SimdOpcode::F32x4Ne,
    "f32x4.lt"                      => SimdOpcode::F32x4Lt,
    "f32x4.gt"                      => SimdOpcode::F32x4Gt,
    "f32x4.le"                      => SimdOpcode::F32x4Le,
    "f32x4.ge"                      => SimdOpcode::F32x4Ge,
    "f64x2.eq"                      => SimdOpcode::F64x2Eq,
    "f64x2.ne"                      => SimdOpcode::F64x2Ne,
    "f64x2.lt"                      => SimdOpcode::F64x2Lt,
    "f64x2.gt"                      => SimdOpcode::F64x2Gt,
    "f64x2.le"                      => SimdOpcode::F64x2Le,
    "f64x2.ge"                      => SimdOpcode::F64x2Ge,
    "v128.not"                      => SimdOpcode::V128Not,
    "v128.and"                      => SimdOpcode::V128And,
    "v128.andnot"                   => SimdOpcode::V128Andnot,
    "v128.or"                       => SimdOpcode::V128Or,
    "v128.xor"                      => SimdOpcode::V128Xor,
    "v128.bitselect"                => SimdOpcode::V128Bitselect,
    "v128.any_true"                 => SimdOpcode::V128AnyTrue,
    "v128.load8_lane"               => SimdOpcode::V128Load8Lane,
    "v128.load16_lane"              => SimdOpcode::V128Load16Lane,
    "v128.load32_lane"              => SimdOpcode::V128Load32Lane,
    "v128.load64_lane"              => SimdOpcode::V128Load64Lane,
    "v128.store8_lane"              => SimdOpcode::V128Store8Lane,
    "v128.store16_lane"             => SimdOpcode::V128Store16Lane,
    "v128.store32_lane"             => SimdOpcode::V128Store32Lane,
    "v128.store64_lane"             => SimdOpcode::V128Store64Lane,
    "v128.load32_zero"              => SimdOpcode::V128Load32Zero,
    "v128.load64_zero"              => SimdOpcode::V128Load64Zero,
    "f32x4.demote_f64x2_zero"       => SimdOpcode::F32x4DemoteF64x2Zero,
    "f64x2.promote_low_f32x4"       => SimdOpcode::F64x2PromoteLowF32x4,
    "i8x16.abs"                     => SimdOpcode::I8x16Abs,
    "i8x16.neg"                     => SimdOpcode::I8x16Neg,
    "i8x16.popcnt"                  => SimdOpcode::I8x16Popcnt,
    "i8x16.all_true"                => SimdOpcode::I8x16AllTrue,
    "i8x16.bitmask"                 => SimdOpcode::I8x16Bitmask,
    "i8x16.narrow_i16x8_s"          => SimdOpcode::I8x16NarrowI16x8S,
    "i8x16.narrow_i16x8_u"          => SimdOpcode::I8x16NarrowI16x8U,
    "f32x4.ceil"                    => SimdOpcode::F32x4Ceil,
    "f32x4.floor"                   => SimdOpcode::F32x4Floor,
    "f32x4.trunc"                   => SimdOpcode::F32x4Trunc,
    "f32x4.nearest"                 => SimdOpcode::F32x4Nearest,
    "i8x16.shl"                     => SimdOpcode::I8x16Shl,
    "i8x16.shr_s"                   => SimdOpcode::I8x16ShrS,
    "i8x16.shr_u"                   => SimdOpcode::I8x16ShrU,
    "i8x16.add"                     => SimdOpcode::I8x16Add,
    "i8x16.add_sat_s"               => SimdOpcode::I8x16AddSatS,
    "i8x16.add_sat_u"               => SimdOpcode::I8x16AddSatU,
    "i8x16.sub"                     => SimdOpcode::I8x16Sub,
    "i8x16.sub_sat_s"               => SimdOpcode::I8x16SubSatS,
    "i8x16.sub_sat_u"               => SimdOpcode::I8x16SubSatU,
    "f64x2.ceil"                    => SimdOpcode::F64x2Ceil,
    "f64x2.floor"                   => SimdOpcode::F64x2Floor,
    "i8x16.min_s"                   => SimdOpcode::I8x16MinS,
    "i8x16.min_u"                   => SimdOpcode::I8x16MinU,
    "i8x16.max_s"                   => SimdOpcode::I8x16MaxS,
    "i8x16.max_u"                   => SimdOpcode::I8x16MaxU,
    "f64x2.trunc"                   => SimdOpcode::F64x2Trunc,
    "i8x16.avgr_u"                  => SimdOpcode::I8x16AvgrU,
    "i16x8.extadd_pairwise_i8x16_s" => SimdOpcode::I16x8ExtaddPairwiseI8x16S,
    "i16x8.extadd_pairwise_i8x16_u" => SimdOpcode::I16x8ExtaddPairwiseI8x16U,
    "i32x4.extadd_pairwise_i16x8_s" => SimdOpcode::I32x4ExtaddPairwiseI16x8S,
    "i32x4.extadd_pairwise_i16x8_u" => SimdOpcode::I32x4ExtaddPairwiseI16x8U,
    "i16x8.abs"                     => SimdOpcode::I16x8Abs,
    "i16x8.neg"                     => SimdOpcode::I16x8Neg,
    "i16x8.q15mulr_sat_s"           => SimdOpcode::I16x8Q15mulrSatS,
    "i16x8.all_true"                => SimdOpcode::I16x8AllTrue,
    "i16x8.bitmask"                 => SimdOpcode::I16x8Bitmask,
    "i16x8.narrow_i32x4_s"          => SimdOpcode::I16x8NarrowI32x4S,
    "i16x8.narrow_i32x4_u"          => SimdOpcode::I16x8NarrowI32x4U,
    "i16x8.extend_low_i8x16_s"      => SimdOpcode::I16x8ExtendLowI8x16S,
    "i16x8.extend_high_i8x16_s"     => SimdOpcode::I16x8ExtendHighI8x16S,
    "i16x8.extend_low_i8x16_u"      => SimdOpcode::I16x8ExtendLowI8x16U,
    "i16x8.extend_high_i8x16_u"     => SimdOpcode::I16x8ExtendHighI8x16U,
    "i16x8.shl"                     => SimdOpcode::I16x8Shl,
    "i16x8.shr_s"                   => SimdOpcode::I16x8ShrS,
    "i16x8.shr_u"                   => SimdOpcode::I16x8ShrU,
    "i16x8.add"                     => SimdOpcode::I16x8Add,
    "i16x8.add_sat_s"               => SimdOpcode::I16x8AddSatS,
    "i16x8.add_sat_u"               => SimdOpcode::I16x8AddSatU,
    "i16x8.sub"                     => SimdOpcode::I16x8Sub,
    "i16x8.sub_sat_s"               => SimdOpcode::I16x8SubSatS,
    "i16x8.sub_sat_u"               => SimdOpcode::I16x8SubSatU,
    "f64x2.nearest"                 => SimdOpcode::F64x2Nearest,
    "i16x8.mul"                     => SimdOpcode::I16x8Mul,
    "i16x8.min_s"                   => SimdOpcode::I16x8MinS,
    "i16x8.min_u"                   => SimdOpcode::I16x8MinU,
    "i16x8.max_s"                   => SimdOpcode::I16x8MaxS,
    "i16x8.max_u"                   => SimdOpcode::I16x8MaxU,
    "i16x8.avgr_u"                  => SimdOpcode::I16x8AvgrU,
    "i16x8.extmul_low_i8x16_s"      => SimdOpcode::I16x8ExtmulLowI8x16S,
    "i16x8.extmul_high_i8x16_s"     => SimdOpcode::I16x8ExtmulHighI8x16S,
    "i16x8.extmul_low_i8x16_u"      => SimdOpcode::I16x8ExtmulLowI8x16U,
    "i16x8.extmul_high_i8x16_u"     => SimdOpcode::I16x8ExtmulHighI8x16U,
    "i32x4.abs"                     => SimdOpcode::I32x4Abs,
    "i32x4.neg"                     => SimdOpcode::I32x4Neg,
    "i32x4.all_true"                => SimdOpcode::I32x4AllTrue,
    "i32x4.bitmask"                 => SimdOpcode::I32x4Bitmask,
    "i32x4.extend_low_i16x8_s"      => SimdOpcode::I32x4ExtendLowI16x8S,
    "i32x4.extend_high_i16x8_s"     => SimdOpcode::I32x4ExtendHighI16x8S,
    "i32x4.extend_low_i16x8_u"      => SimdOpcode::I32x4ExtendLowI16x8U,
    "i32x4.extend_high_i16x8_u"     => SimdOpcode::I32x4ExtendHighI16x8U,
    "i32x4.shl"                     => SimdOpcode::I32x4Shl,
    "i32x4.shr_s"                   => SimdOpcode::I32x4ShrS,
    "i32x4.shr_u"                   => SimdOpcode::I32x4ShrU,
    "i32x4.add"                     => SimdOpcode::I32x4Add,
    "i32x4.sub"                     => SimdOpcode::I32x4Sub,
    "i32x4.mul"                     => SimdOpcode::I32x4Mul,
    "i32x4.min_s"                   => SimdOpcode::I32x4MinS,
    "i32x4.min_u"                   => SimdOpcode::I32x4MinU,
    "i32x4.max_s"                   => SimdOpcode::I32x4MaxS,
    "i32x4.max_u"                   => SimdOpcode::I32x4MaxU,
    "i32x4.dot_i16x8_s"             => SimdOpcode::I32x4DotI16x8S,
    "i32x4.extmul_low_i16x8_s"      => SimdOpcode::I32x4ExtmulLowI16x8S,
    "i32x4.extmul_high_i16x8_s"     => SimdOpcode::I32x4ExtmulHighI16x8S,
    "i32x4.extmul_low_i16x8_u"      => SimdOpcode::I32x4ExtmulLowI16x8U,
    "i32x4.extmul_high_i16x8_u"     => SimdOpcode::I32x4ExtmulHighI16x8U,
    "i64x2.abs"                     => SimdOpcode::I64x2Abs,
    "i64x2.neg"                     => SimdOpcode::I64x2Neg,
    "i64x2.all_true"                => SimdOpcode::I64x2AllTrue,
    "i64x2.bitmask"                 => SimdOpcode::I64x2Bitmask,
    "i64x2.extend_low_i32x4_s"      => SimdOpcode::I64x2ExtendLowI32x4S,
    "i64x2.extend_high_i32x4_s"     => SimdOpcode::I64x2ExtendHighI32x4S,
    "i64x2.extend_low_i32x4_u"      => SimdOpcode::I64x2ExtendLowI32x4U,
    "i64x2.extend_high_i32x4_u"     => SimdOpcode::I64x2ExtendHighI32x4U,
    "i64x2.shl"                     => SimdOpcode::I64x2Shl,
    "i64x2.shr_s"                   => SimdOpcode::I64x2ShrS,
    "i64x2.shr_u"                   => SimdOpcode::I64x2ShrU,
    "i64x2.add"                     => SimdOpcode::I64x2Add,
    "i64x2.sub"                     => SimdOpcode::I64x2Sub,
    "i64x2.mul"                     => SimdOpcode::I64x2Mul,
    "i64x2.eq"                      => SimdOpcode::I64x2Eq,
    "i64x2.ne"                      => SimdOpcode::I64x2Ne,
    "i64x2.lt_s"                    => SimdOpcode::I64x2LtS,
    "i64x2.gt_s"                    => SimdOpcode::I64x2GtS,
    "i64x2.le_s"                    => SimdOpcode::I64x2LeS,
    "i64x2.ge_s"                    => SimdOpcode::I64x2GeS,
    "i64x2.extmul_low_i32x4_s"      => SimdOpcode::I64x2ExtmulLowI32x4S,
    "i64x2.extmul_high_i32x4_s"     => SimdOpcode::I64x2ExtmulHighI32x4S,
    "i64x2.extmul_low_i32x4_u"      => SimdOpcode::I64x2ExtmulLowI32x4U,
    "i64x2.extmul_high_i32x4_u"     => SimdOpcode::I64x2ExtmulHighI32x4U,
    "f32x4.abs"                     => SimdOpcode::F32x4Abs,
    "f32x4.neg"                     => SimdOpcode::F32x4Neg,
    "f32x4.sqrt"                    => SimdOpcode::F32x4Sqrt,
    "f32x4.add"                     => SimdOpcode::F32x4Add,
    "f32x4.sub"                     => SimdOpcode::F32x4Sub,
    "f32x4.mul"                     => SimdOpcode::F32x4Mul,
    "f32x4.div"                     => SimdOpcode::F32x4Div,
    "f32x4.min"                     => SimdOpcode::F32x4Min,
    "f32x4.max"                     => SimdOpcode::F32x4Max,
    "f32x4.pmin"                    => SimdOpcode::F32x4Pmin,
    "f32x4.pmax"                    => SimdOpcode::F32x4Pmax,
    "f64x2.abs"                     => SimdOpcode::F64x2Abs,
    "f64x2.neg"                     => SimdOpcode::F64x2Neg,
    "f64x2.sqrt"                    => SimdOpcode::F64x2Sqrt,
    "f64x2.add"                     => SimdOpcode::F64x2Add,
    "f64x2.sub"                     => SimdOpcode::F64x2Sub,
    "f64x2.mul"                     => SimdOpcode::F64x2Mul,
    "f64x2.div"                     => SimdOpcode::F64x2Div,
    "f64x2.min"                     => SimdOpcode::F64x2Min,
    "f64x2.max"                     => SimdOpcode::F64x2Max,
    "f64x2.pmin"                    => SimdOpcode::F64x2Pmin,
    "f64x2.pmax"                    => SimdOpcode::F64x2Pmax,
    "i32x4.trunc_sat_f32x4_s"       => SimdOpcode::I32x4TruncSatF32x4S,
    "i32x4.trunc_sat_f32x4_u"       => SimdOpcode::I32x4TruncSatF32x4U,
    "f32x4.convert_i32x4_s"         => SimdOpcode::F32x4ConvertI32x4S,
    "f32x4.convert_i32x4_u"         => SimdOpcode::F32x4ConvertI32x4U,
    "i32x4.trunc_sat_f64x2_s_zero"  => SimdOpcode::I32x4TruncSatF64x2SZero,
    "i32x4.trunc_sat_f64x2_u_zero"  => SimdOpcode::I32x4TruncSatF64x2UZero,
    "f64x2.convert_low_i32x4_s"     => SimdOpcode::F64x2ConvertLowI32x4S,
    "f64x2.convert_low_i32x4_u"     => SimdOpcode::F64x2ConvertLowI32x4U,
    # Relaxed SIMD
    "i8x16.relaxed_swizzle"               => SimdOpcode::I8x16RelaxedSwizzle,
    "i32x4.relaxed_trunc_f32x4_s"         => SimdOpcode::I32x4RelaxedTruncF32x4S,
    "i32x4.relaxed_trunc_f32x4_u"         => SimdOpcode::I32x4RelaxedTruncF32x4U,
    "i32x4.relaxed_trunc_f64x2_s_zero"    => SimdOpcode::I32x4RelaxedTruncF64x2SZero,
    "i32x4.relaxed_trunc_f64x2_u_zero"    => SimdOpcode::I32x4RelaxedTruncF64x2UZero,
    "f32x4.relaxed_madd"                  => SimdOpcode::F32x4RelaxedMadd,
    "f32x4.relaxed_nmadd"                 => SimdOpcode::F32x4RelaxedNmadd,
    "f64x2.relaxed_madd"                  => SimdOpcode::F64x2RelaxedMadd,
    "f64x2.relaxed_nmadd"                 => SimdOpcode::F64x2RelaxedNmadd,
    "i8x16.relaxed_laneselect"            => SimdOpcode::I8x16RelaxedLaneselect,
    "i16x8.relaxed_laneselect"            => SimdOpcode::I16x8RelaxedLaneselect,
    "i32x4.relaxed_laneselect"            => SimdOpcode::I32x4RelaxedLaneselect,
    "i64x2.relaxed_laneselect"            => SimdOpcode::I64x2RelaxedLaneselect,
    "f32x4.relaxed_min"                   => SimdOpcode::F32x4RelaxedMin,
    "f32x4.relaxed_max"                   => SimdOpcode::F32x4RelaxedMax,
    "f64x2.relaxed_min"                   => SimdOpcode::F64x2RelaxedMin,
    "f64x2.relaxed_max"                   => SimdOpcode::F64x2RelaxedMax,
    "i16x8.relaxed_q15mulr_s"             => SimdOpcode::I16x8RelaxedQ15mulrS,
    "i16x8.relaxed_dot_i8x16_i7x16_s"     => SimdOpcode::I16x8RelaxedDotI8x16I7x16S,
    "i32x4.relaxed_dot_i8x16_i7x16_add_s" => SimdOpcode::I32x4RelaxedDotI8x16I7x16AddS,
  }

  SIMD_OPCODE_TO_NAME = SIMD_NAME_TO_OPCODE.invert

  # Simple SIMD instruction with no immediate operands.
  #
  # Represents `0xFD`-prefixed vector arithmetic, comparison, bitwise, splat,
  # conversion, and relaxed SIMD instructions that operate purely on stack values.
  #
  # ```
  # inst = Awsm::AST::SimdInstruction.new(Awsm::AST::SimdOpcode::I32x4Add)
  # inst.simd_opcode # => Awsm::AST::SimdOpcode::I32x4Add
  # ```
  class SimdInstruction < Instruction
    # The SIMD opcode identifying the operation
    getter simd_opcode : SimdOpcode

    # Creates a new simple SIMD instruction.
    #
    # - *simd_opcode* : The `SimdOpcode` for this instruction
    def initialize(@simd_opcode : SimdOpcode)
      super(Opcode::Nop)
    end
  end

  # Constant 128-bit vector instruction (`v128.const`).
  #
  # Pushes a 16-byte literal vector constant onto the stack.
  #
  # ```
  # bytes = StaticArray(UInt8, 16).new(0_u8)
  # inst = Awsm::AST::SimdConstInstruction.new(bytes)
  # ```
  class SimdConstInstruction < Instruction
    # The 16-byte vector constant immediate
    getter bytes : StaticArray(UInt8, 16)

    # Creates a new `v128.const` instruction.
    #
    # - *bytes* : 16-byte immediate payload
    def initialize(@bytes : StaticArray(UInt8, 16))
      super(Opcode::Nop)
    end
  end

  # Byte shuffle instruction (`i8x16.shuffle`).
  #
  # Constructs a new `v128` by selecting 16 bytes from two input vectors using
  # 16 immediate lane indices in the range `0..31`.
  #
  # ```
  # lanes = StaticArray(UInt8, 16).new { |i| i.to_u8 }
  # inst = Awsm::AST::SimdShuffleInstruction.new(lanes)
  # ```
  class SimdShuffleInstruction < Instruction
    # The 16 immediate lane indices (each in `0..31`)
    getter lanes : StaticArray(UInt8, 16)

    # Creates a new `i8x16.shuffle` instruction.
    #
    # - *lanes* : 16 lane indices selecting bytes from the two input vectors
    def initialize(@lanes : StaticArray(UInt8, 16))
      super(Opcode::Nop)
    end
  end

  # SIMD lane extraction or replacement instruction.
  #
  # Represents `extract_lane` and `replace_lane` instructions across all vector
  # lane shapes (`i8x16`, `i16x8`, `i32x4`, `i64x2`, `f32x4`, `f64x2`).
  #
  # ```
  # inst = Awsm::AST::SimdLaneInstruction.new(Awsm::AST::SimdOpcode::I32x4ExtractLane, 2_u8)
  # inst.lane # => 2_u8
  # ```
  class SimdLaneInstruction < Instruction
    # The SIMD lane opcode
    getter simd_opcode : SimdOpcode
    # Zero-based lane index immediate
    getter lane : UInt8

    # Creates a new SIMD lane instruction.
    #
    # - *simd_opcode* : The lane extraction or replacement `SimdOpcode`
    # - *lane* : Zero-based lane index immediate
    def initialize(@simd_opcode : SimdOpcode, @lane : UInt8)
      super(Opcode::Nop)
    end
  end

  # SIMD memory load or store instruction.
  #
  # Represents `v128.load`, widening/splat/zero-extending vector loads, and
  # `v128.store` instructions that take a `MemArg` immediate.
  #
  # ```
  # memarg = Awsm::AST::MemArg.new(align: 4_u32, offset: 0)
  # inst = Awsm::AST::SimdMemInstruction.new(Awsm::AST::SimdOpcode::V128Load, memarg)
  # ```
  class SimdMemInstruction < Instruction
    # The SIMD memory opcode
    getter simd_opcode : SimdOpcode
    # Memory alignment, offset, and memory index immediate
    getter memarg : MemArg

    # Creates a new SIMD memory instruction.
    #
    # - *simd_opcode* : The SIMD memory load or store `SimdOpcode`
    # - *memarg* : Memory argument specifying alignment, offset, and memory index
    def initialize(@simd_opcode : SimdOpcode, @memarg : MemArg)
      super(Opcode::Nop)
    end
  end

  # SIMD memory lane load or store instruction.
  #
  # Represents `v128.load*_lane` and `v128.store*_lane` instructions that load
  # or store a single lane between linear memory and a `v128` vector.
  #
  # ```
  # memarg = Awsm::AST::MemArg.new(align: 2_u32, offset: 0)
  # inst = Awsm::AST::SimdMemLaneInstruction.new(
  #   Awsm::AST::SimdOpcode::V128Load32Lane,
  #   memarg,
  #   1_u8
  # )
  # ```
  class SimdMemLaneInstruction < Instruction
    # The SIMD memory lane opcode
    getter simd_opcode : SimdOpcode
    # Memory alignment, offset, and memory index immediate
    getter memarg : MemArg
    # Target lane index immediate
    getter lane : UInt8

    # Creates a new SIMD memory lane instruction.
    #
    # - *simd_opcode* : The SIMD memory lane `SimdOpcode`
    # - *memarg* : Memory argument specifying alignment, offset, and memory index
    # - *lane* : Zero-based lane index immediate
    def initialize(@simd_opcode : SimdOpcode, @memarg : MemArg, @lane : UInt8)
      super(Opcode::Nop)
    end
  end
end
