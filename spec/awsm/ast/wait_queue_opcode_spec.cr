require "../../spec_helper"

private alias AST = Awsm::AST
private alias Opcode = Awsm::AST::WaitQueueOpcode

describe Awsm::AST::WaitQueueOpcode do
  it "names every instruction" do
    Opcode.values.map(&.to_name).should eq(%w(struct.wait waitqueue.notify waitqueue.new array.wait global.wait table.wait memory.wait32 memory.wait64))
    Opcode.each { |opcode| Opcode.from_name(opcode.to_name).should eq(opcode) }
    Opcode.from_name("memory.wait").should be_nil
  end

  it "tells where each instruction looks" do
    Opcode.values.map(&.place).should eq([
      AST::WaitPlace::Struct, nil, nil, AST::WaitPlace::Array, AST::WaitPlace::Global, AST::WaitPlace::Table,
      AST::WaitPlace::Memory, AST::WaitPlace::Memory,
    ])
  end

  it "shares no number with another instruction" do
    numbers = Opcode.values.map(&.value) + AST::AtomicOpcode.values.map(&.value) + AST::AtomicObjectOpcode.values.map(&.value)
    numbers.uniq.size.should eq(numbers.size)
    # What V8 and Binaryen use.
    {Opcode::StructWait, Opcode::WaitqueueNotify, Opcode::WaitqueueNew, Opcode::ArrayWait}.map(&.value).should eq({5, 6, 7, 8})
  end

  it "keeps the immediates of an instruction" do
    instruction = AST::WaitQueueInstruction.new(:struct_wait, 2_u32, 3_u32)
    {instruction.name, instruction.index, instruction.field_idx}.should eq({"struct.wait", 2, 3})
    instruction.wait_opcode.should eq(Opcode::StructWait)
    AST::WaitQueueInstruction.new(:waitqueue_new).index.should eq(0)
  end
end

describe Awsm::AST::PublishInstruction do
  it "has a name" do
    AST::PublishInstruction.new.name.should eq("publish")
    AST::AtomicOpcode::Publish.value.should eq(0x0F)
    AST::AtomicOpcode::Publish.operation.publish?.should be_true
    AST::AtomicOpcode::Publish.access_size.should be_nil
  end
end

describe Awsm::AST::AtomicMemInstruction do
  it "keeps an ordering that is stated" do
    memarg = AST::MemArg.new(2_u32, 0)
    AST::AtomicMemInstruction.new(:i32_atomic_load, memarg).ordering.should be_nil
    AST::AtomicMemInstruction.new(:i32_atomic_load, memarg, AST::MemoryOrdering::AcqRel).ordering.should eq(AST::MemoryOrdering::AcqRel)
    AST::AtomicFenceInstruction.new.ordering.seq_cst?.should be_true
    AST::AtomicFenceInstruction.new(:acq_rel).ordering.acq_rel?.should be_true
  end
end
