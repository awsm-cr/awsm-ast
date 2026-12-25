module Awsm::AST
  # Instructions behind the `0xFB` prefix: garbage collected objects, casts and
  # `i31`. `RefTest` and `RefCast` share their names with the variants that
  # accept null; the name maps to the former.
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
    # From the shared-everything-threads proposal.
    RefI31Shared = 0x1F

    # Text format name, for example `"array.len"`.
    def to_name : String
      GC_OPCODE_NAMES[self]
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : GcOpcode?
      GC_OPCODE_NAMES_INDEX[name]?
    end
  end

  private GC_OPCODE_NAMES = {
    GcOpcode::StructNew        => "struct.new",
    GcOpcode::StructNewDefault => "struct.new_default",
    GcOpcode::StructGet        => "struct.get",
    GcOpcode::StructGetS       => "struct.get_s",
    GcOpcode::StructGetU       => "struct.get_u",
    GcOpcode::StructSet        => "struct.set",
    GcOpcode::ArrayNew         => "array.new",
    GcOpcode::ArrayNewDefault  => "array.new_default",
    GcOpcode::ArrayNewFixed    => "array.new_fixed",
    GcOpcode::ArrayNewData     => "array.new_data",
    GcOpcode::ArrayNewElem     => "array.new_elem",
    GcOpcode::ArrayGet         => "array.get",
    GcOpcode::ArrayGetS        => "array.get_s",
    GcOpcode::ArrayGetU        => "array.get_u",
    GcOpcode::ArraySet         => "array.set",
    GcOpcode::ArrayLen         => "array.len",
    GcOpcode::ArrayFill        => "array.fill",
    GcOpcode::ArrayCopy        => "array.copy",
    GcOpcode::ArrayInitData    => "array.init_data",
    GcOpcode::ArrayInitElem    => "array.init_elem",
    GcOpcode::RefTest          => "ref.test",
    GcOpcode::RefTestNull      => "ref.test",
    GcOpcode::RefCast          => "ref.cast",
    GcOpcode::RefCastNull      => "ref.cast",
    GcOpcode::BrOnCast         => "br_on_cast",
    GcOpcode::BrOnCastFail     => "br_on_cast_fail",
    GcOpcode::AnyConvertExtern => "any.convert_extern",
    GcOpcode::ExternConvertAny => "extern.convert_any",
    GcOpcode::RefI31           => "ref.i31",
    GcOpcode::I31GetS          => "i31.get_s",
    GcOpcode::I31GetU          => "i31.get_u",
    GcOpcode::RefI31Shared     => "ref.i31_shared",
  }

  private GC_OPCODE_NAMES_INDEX = GC_OPCODE_NAMES.to_a.reverse!.to_h { |opcode, name| {name, opcode} }
end
