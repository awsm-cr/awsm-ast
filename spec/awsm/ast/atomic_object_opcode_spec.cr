require "../../spec_helper"

private alias Opcode = Awsm::AST::AtomicObjectOpcode

describe Awsm::AST::AtomicObjectOpcode do
  it "names every instruction" do
    Opcode.values.map(&.value).should eq((0x4F_u32..0x71_u32).to_a)
    Opcode::GlobalAtomicGet.to_name.should eq("global.atomic.get")
    Opcode::StructAtomicGetS.to_name.should eq("struct.atomic.get_s")
    Opcode::ArrayAtomicRmwCmpxchg.to_name.should eq("array.atomic.rmw.cmpxchg")
    Opcode.each { |opcode| Opcode.from_name(opcode.to_name).should eq(opcode) }
    Opcode.from_name("table.atomic.rmw.add").should be_nil
  end

  it "tells what each instruction does" do
    Opcode::GlobalAtomicRmwCmpxchg.place.should eq(Awsm::AST::AtomicPlace::Global)
    Opcode::TableAtomicGet.place.should eq(Awsm::AST::AtomicPlace::Table)
    Opcode::StructAtomicRmwCmpxchg.place.should eq(Awsm::AST::AtomicPlace::Struct)
    Opcode::ArrayAtomicGet.place.should eq(Awsm::AST::AtomicPlace::Array)
    Opcode::StructAtomicRmwXor.operation.should eq(Awsm::AST::AtomicOperation::Xor)
    Opcode::ArrayAtomicSet.operation.should eq(Awsm::AST::AtomicOperation::Store)
    Opcode::StructAtomicGetS.signed?.should be_true
    Opcode::ArrayAtomicGetU.signed?.should be_false
    Opcode::ArrayAtomicGet.signed?.should be_nil
  end

  it "keeps the immediates of an instruction" do
    instruction = Awsm::AST::AtomicObjectInstruction.new(Opcode::StructAtomicSet, :acq_rel, 2_u32, 3_u32)
    instruction.name.should eq("struct.atomic.set")
    instruction.ordering.to_wat.should eq("acqrel")
    instruction.index.should eq(2)
    instruction.field_idx.should eq(3)
    Awsm::AST::AtomicPauseInstruction.new.name.should eq("pause")
    Awsm::AST::AtomicOpcode::Pause.operation.pause?.should be_true
    Awsm::AST::MemoryOrdering::SeqCst.to_wat.should eq("seqcst")
  end
end
