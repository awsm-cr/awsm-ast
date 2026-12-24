require "../../spec_helper"

private alias T = Awsm::Types

describe Awsm::Types::TypeSection do
  it "tracks recursion groups" do
    signature = T::FuncType.new([T::ValueType::I32], [] of T::ValueType)
    types = T::TypeSection.new
    types.add_group([T::SubType.new(signature), T::SubType.new(T::StructType.new)])
    types.add_group([] of T::SubType)
    types << signature
    types.groups.should eq([0...2, 2...2, 2...3])
    types.size.should eq(3)
    # The first definition belongs to a larger group, so it is another type.
    types.index_of(signature).should eq(2)
    types.intern(signature).should eq(2)
    types.intern(T::FuncType.new([] of T::ValueType, [] of T::ValueType)).should eq(3)
  end

  it "forgets everything when cleared" do
    signature = T::FuncType.new([T::ValueType::I32], [] of T::ValueType)
    types = T::TypeSection.new
    types << T::StructType.new
    types << signature
    types.clear.size.should eq(0)
    types.groups.should be_empty
    types.index_of(signature).should be_nil
    types.intern(signature).should eq(0)
  end

  it "raises typed errors for wrong lookups" do
    types = T::TypeSection.new
    types << T::StructType.new([T::FieldType.new(T::PackedType::I8)])
    types << T::ArrayType.new(T::FieldType.new(T::ValueType::I64, true))
    types << T::FuncType.new([] of T::ValueType, [] of T::ValueType)
    types.struct_type(0_u32).fields[0].unpacked.should eq(T::ValueType::I32)
    types.struct_type(0_u32).fields[0].packed?.should be_true
    types.array_type(1_u32).element.unpacked.should eq(T::ValueType::I64)
    types.func_type(2_u32).params.size.should eq(0)
    expect_raises(Awsm::Error::ValidationError) { types.func_type(0_u32) }
    expect_raises(Awsm::Error::ValidationError) { types.struct_type(1_u32) }
    expect_raises(Awsm::Error::ValidationError) { types.array_type(2_u32) }
    expect_raises(Awsm::Error::InvalidTypeIndex) { types.func_type(3_u32) }
  end
end
