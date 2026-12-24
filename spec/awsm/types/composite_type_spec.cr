require "../../spec_helper"

private alias T = Awsm::Types

describe Awsm::Types::SubType do
  it "converts to string" do
    bytes = T::ArrayType.new(T::FieldType.new(T::PackedType::I8, mutable: true))
    fields = T::StructType.new([T::FieldType.new(T::ValueType::I32), T::FieldType.new(T::PackedType::I16)])
    T::SubType.new(T::FuncType.new([T::ValueType::I32], [] of T::ValueType)).to_s.should eq("func [i32] -> []")
    T::SubType.new(bytes, final: false).to_s.should eq("sub array (mut i8)")
    T::SubType.new(fields, super_types: [3_u32]).to_s.should eq("sub final 3 struct [i32, i16]")
  end
end

describe Awsm::Types::MemType do
  it "converts to its text format form" do
    limits = T::Limits.new(1, 2, memory64: true)
    T::MemType.new(limits).to_s.should eq("i64 1 2")
    T::TableType.new(limits, T::ValueType::FuncRef).to_s.should eq("i64 1 2 funcref")
  end
end
