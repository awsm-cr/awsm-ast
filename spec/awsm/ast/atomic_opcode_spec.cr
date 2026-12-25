require "../../spec_helper"

private alias AtomicOpcode = Awsm::AST::AtomicOpcode

describe AtomicOpcode do
  it "has the names and encodings of the threads proposal, pause and publish" do
    {
      0x00 => "memory.atomic.notify", 0x01 => "memory.atomic.wait32", 0x02 => "memory.atomic.wait64",
      0x03 => "atomic.fence", 0x04 => "pause", 0x0F => "publish", 0x10 => "i32.atomic.load", 0x16 => "i64.atomic.load32_u",
      0x17 => "i32.atomic.store", 0x19 => "i32.atomic.store8", 0x1E => "i32.atomic.rmw.add",
      0x28 => "i32.atomic.rmw16.sub_u", 0x32 => "i64.atomic.rmw32.and_u", 0x34 => "i64.atomic.rmw.or",
      0x3E => "i64.atomic.rmw8.xor_u", 0x41 => "i32.atomic.rmw.xchg", 0x4E => "i64.atomic.rmw32.cmpxchg_u",
    }.each { |code, name| AtomicOpcode.new(code.to_u32).to_name.should eq(name) }
    AtomicOpcode.values.size.should eq(69)
    AtomicOpcode.each { |opcode| AtomicOpcode.from_name(opcode.to_name).should eq(opcode) }
    AtomicOpcode.from_name("i32.atomic.rmw.nand").should be_nil
  end

  it "knows the operation, type and size that the name states" do
    AtomicOpcode.each do |opcode|
      name = opcode.to_name
      next unless name =~ /^(i32|i64)\.atomic\.(?:rmw(\d*)\.)?([a-z]+)(\d*)/
      type, rmw_bits, operation, bits = $~[1], $~[2]?, $~[3], $~[4]
      opcode.value_type.to_s.should eq(type)
      opcode.operation.to_s.downcase.should eq(operation)
      opcode.operation.read_modify_write?.should eq(!rmw_bits.nil?)
      width = rmw_bits.presence || bits.presence || type.lchop('i')
      opcode.access_size.should eq(width.to_i // 8)
    end
    AtomicOpcode::MemoryAtomicNotify.operation.notify?.should be_true
    AtomicOpcode::MemoryAtomicNotify.access_size.should eq(4)
    AtomicOpcode::MemoryAtomicWait32.operation.wait?.should be_true
    AtomicOpcode::MemoryAtomicWait64.access_size.should eq(8)
    AtomicOpcode::MemoryAtomicWait64.value_type.should eq(Awsm::Types::ValueType::I64)
    AtomicOpcode::AtomicFence.operation.fence?.should be_true
    AtomicOpcode::AtomicFence.access_size.should be_nil
  end

  it "names its instructions" do
    Awsm::AST::AtomicFenceInstruction.new.name.should eq("atomic.fence")
    memarg = Awsm::AST::MemArg.new(2_u32, 0_u64)
    Awsm::AST::AtomicMemInstruction.new(:i32_atomic_rmw_add, memarg).name.should eq("i32.atomic.rmw.add")
  end
end
