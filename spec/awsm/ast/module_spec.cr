require "../../spec_helper"

private alias T = Awsm::Types
private alias AST = Awsm::AST

describe Awsm::AST::Opcode do
  it "round-trips every instruction name" do
    {% for enum_name in %w(Opcode FcOpcode SimdOpcode) %}
      AST::{{enum_name.id}}.each do |opcode|
        found = AST::{{enum_name.id}}.from_name(opcode.to_name)
        found.should eq(opcode) unless opcode.to_name == "select"
      end
    {% end %}
    AST::GcOpcode.each do |opcode|
      AST::GcOpcode.from_name(opcode.to_name).not_nil!.to_name.should eq(opcode.to_name)
    end
    AST::Opcode.from_name("select").should eq(AST::Opcode::Select)
    AST::GcOpcode.from_name("ref.test").should eq(AST::GcOpcode::RefTest)
    AST::Opcode.from_name("get_local").should be_nil
  end
end

describe Awsm::AST::Instruction do
  it "reports the name behind a prefix" do
    zeros = StaticArray(UInt8, 16).new(0_u8)
    memarg = AST::MemArg.new(0_u32, 0)
    {
      AST::MemoryInitInstruction.new(0_u32)                                         => "memory.init",
      AST::DataDropInstruction.new(0_u32)                                           => "data.drop",
      AST::MemoryCopyInstruction.new                                                => "memory.copy",
      AST::MemoryFillInstruction.new                                                => "memory.fill",
      AST::TableInitInstruction.new(0_u32)                                          => "table.init",
      AST::ElemDropInstruction.new(0_u32)                                           => "elem.drop",
      AST::TableCopyInstruction.new                                                 => "table.copy",
      AST::TableGrowInstruction.new                                                 => "table.grow",
      AST::TableSizeInstruction.new                                                 => "table.size",
      AST::TableFillInstruction.new                                                 => "table.fill",
      AST::FcInstruction.new(AST::FcOpcode::I32TruncSatF32S)                        => "i32.trunc_sat_f32_s",
      AST::GcSimpleInstruction.new(AST::GcOpcode::ArrayLen)                         => "array.len",
      AST::GcTypeInstruction.new(AST::GcOpcode::StructNew, 0_u32)                   => "struct.new",
      AST::GcStructFieldInstruction.new(AST::GcOpcode::StructGet, 0_u32, 0_u32)     => "struct.get",
      AST::GcArrayNewFixedInstruction.new(0_u32, 0_u32)                             => "array.new_fixed",
      AST::GcArraySegInstruction.new(AST::GcOpcode::ArrayNewData, 0_u32, 0_u32)     => "array.new_data",
      AST::GcArrayCopyInstruction.new(0_u32, 0_u32)                                 => "array.copy",
      AST::SimdInstruction.new(AST::SimdOpcode::V128Not)                            => "v128.not",
      AST::SimdConstInstruction.new(zeros)                                          => "v128.const",
      AST::SimdShuffleInstruction.new(zeros)                                        => "i8x16.shuffle",
      AST::SimdLaneInstruction.new(AST::SimdOpcode::I32x4ExtractLane, 0_u8)         => "i32x4.extract_lane",
      AST::SimdMemInstruction.new(AST::SimdOpcode::V128Load, memarg)                => "v128.load",
      AST::SimdMemLaneInstruction.new(AST::SimdOpcode::V128Load8Lane, memarg, 0_u8) => "v128.load8_lane",
      AST::SimpleInstruction.new(AST::Opcode::I32Add)                               => "i32.add",
    }.each { |instruction, name| instruction.name.should eq(name) }
    cast = AST::GcRefCastInstruction.new(AST::GcOpcode::RefCastNull, T::HeapType.concrete(1_u32))
    cast.name.should eq("ref.cast")
    cast.ref_type.to_s.should eq("(ref null 1)")
    branch = AST::GcBrOnCastInstruction.new(AST::GcOpcode::BrOnCast, 0_u32, T::ValueType::AnyRef.ref_type!, cast.ref_type)
    branch.name.should eq("br_on_cast")
  end

  it "classifies vector instructions by their immediates" do
    AST::SimdOpcode::V128Load32Zero.mem_op?.should be_true
    AST::SimdOpcode::V128Store8Lane.mem_lane_op?.should be_true
    AST::SimdOpcode::F64x2ReplaceLane.lane_op?.should be_true
    AST::SimdOpcode::V128Not.mem_op?.should be_false
    AST::CatchClause::Kind::CatchAllRef.to_wat.should eq("catch_all_ref")
    AST::CatchClause::Kind::CatchAllRef.ref?.should be_true
    AST::CatchClause::Kind::Catch.ref?.should be_false
  end
end

describe Awsm::AST::Module do
  it "orders imports before definitions in every index space" do
    memory = T::MemType.new(T::Limits.new(1))
    table = T::TableType.new(T::Limits.new(1), T::ValueType::FuncRef)
    global = T::GlobalType.new(T::ValueType::I32, false)
    mod = AST::Module.new("name.wasm")
    {
      AST::Import::FunctionImport.new(4_u32), AST::Import::TableImport.new(table),
      AST::Import::MemoryImport.new(memory), AST::Import::GlobalImport.new(global),
      AST::Import::TagImport.new(T::TagType.new(5_u32)),
    }.each { |descriptor| mod.imports << AST::Import.new("m", "n", descriptor) }
    empty = [] of AST::Instruction
    mod.functions << AST::Function.new(7_u32, [] of T::ValueType, empty)
    mod.tables << AST::Table.new(table)
    mod.memories << memory
    mod.globals << AST::Global.new(global, empty)
    mod.tags << T::TagType.new(6_u32)

    spaces = AST::IndexSpaces.new(mod)
    spaces.functions.should eq([4_u32, 7_u32])
    spaces.tables.should eq([table, table])
    spaces.memories.should eq([memory, memory])
    spaces.globals.should eq([global, global])
    spaces.tags.map(&.type_idx).should eq([5_u32, 6_u32])
    mod.function_count.should eq(2)
    {mod.import_func_count, mod.import_table_count, mod.import_memory_count,
     mod.import_global_count, mod.import_tag_count}.should eq({1, 1, 1, 1, 1})
    mod.imports.map(&.kind.to_wat).should eq(%w(func table memory global tag))
  end

  it "maps section kinds to identifiers in order" do
    AST::SectionKind.values.map(&.id).should eq([1, 2, 3, 4, 5, 13, 6, 7, 8, 9, 12, 10, 11])
    AST::SectionKind.from_id?(13_u8).should eq(AST::SectionKind::Tag)
    AST::SectionKind.from_id?(14_u8).should be_nil
  end

  it "builds segments" do
    empty = [] of AST::Instruction
    AST::Element.active(1_u32, empty, T::ValueType::FuncRef, [empty]).table_idx.should eq(1)
    AST::Element.passive(T::ValueType::FuncRef, [empty]).mode.passive?.should be_true
    AST::Element.declarative(T::ValueType::FuncRef, [empty]).mode.declarative?.should be_true
    AST::Data.active(1_u32, empty, Bytes[1]).mem_idx.should eq(1)
    AST::Data.passive(Bytes[1]).mode.passive?.should be_true
    AST::CustomSection.new("n", Bytes[1]).after.should eq(AST::SectionKind::Data)
    AST::BlockType.type_idx(3_u32).type_index.should eq(3)
    AST::BlockType.value(T::ValueType::I32).value_type.should eq(T::ValueType::I32)
    AST::BlockType.empty.kind.empty?.should be_true
  end
end
