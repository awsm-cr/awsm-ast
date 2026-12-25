require "../spec_helper"

private alias VT = Awsm::Types::ValueType

describe Awsm::Types::ValueType do
  it "creates value types from bytes" do
    Awsm::Types::ValueType.from_byte(0x7F).should eq(Awsm::Types::ValueType::I32)
    Awsm::Types::ValueType.from_byte(0x7E).should eq(Awsm::Types::ValueType::I64)
    Awsm::Types::ValueType.from_byte(0x7D).should eq(Awsm::Types::ValueType::F32)
    Awsm::Types::ValueType.from_byte(0x7C).should eq(Awsm::Types::ValueType::F64)
    Awsm::Types::ValueType.from_byte(0x70).should eq(Awsm::Types::ValueType::FuncRef)
  end

  it "distinguishes every kind of reference" do
    VT::FuncRef.func_ref?.should be_true
    VT.ref(Awsm::Types::AbstractHeapType::Func, nullable: false).func_ref?.should be_false
    concrete = VT.ref(3_u32, nullable: false)
    concrete.to_s.should eq("(ref 3)")
    concrete.reference?.should be_true
    concrete.defaultable?.should be_false
    concrete.ref_type!.with_nullable(true).to_s.should eq("(ref null 3)")
    VT::NullExternRef.to_s.should eq("nullexternref")
    VT::I32.number?.should be_true
    VT.bottom.to_s.should eq("bot")
    expect_raises(Awsm::Error::ValidationError) { VT::I32.ref_type! }
    expect_raises(Awsm::Error::ParseError) { concrete.to_byte }
    expect_raises(Awsm::Error::ParseError) { VT.from_byte(0x64) }
    {% for name in %w(i32 i64 f32 f64 v128 func_ref extern_ref any_ref eq_ref i31_ref struct_ref array_ref exn_ref null_ref null_extern_ref null_func_ref null_exn_ref wait_queue_ref null_wait_queue_ref) %}
      VT::{{name.camelcase.id}}.{{name.id}}?.should be_true
      VT.from_byte(VT::{{name.camelcase.id}}.to_byte).should eq(VT::{{name.camelcase.id}})
    {% end %}
  end

  it "parses heap type keywords" do
    Awsm::Types::AbstractHeapType.each { |t| Awsm::Types::AbstractHeapType.from_wat(t.to_wat).should eq(t) }
    Awsm::Types::AbstractHeapType.from_wat("funcref").should be_nil
    Awsm::Types::HeapType.bottom.to_s.should eq("bot")
    Awsm::Types::HeapType.concrete(UInt32::MAX).type_index.should eq(UInt32::MAX)
  end

  it "converts to string" do
    Awsm::Types::ValueType::I32.to_s.should eq("i32")
    Awsm::Types::ValueType::I64.to_s.should eq("i64")
    Awsm::Types::ValueType::F32.to_s.should eq("f32")
    Awsm::Types::ValueType::F64.to_s.should eq("f64")
  end
end

describe Awsm::Types::FuncType do
  it "creates function types" do
    ft = Awsm::Types::FuncType.new([Awsm::Types::ValueType::I32, Awsm::Types::ValueType::I32], [Awsm::Types::ValueType::I32])
    ft.params.size.should eq(2)
    ft.results.size.should eq(1)
  end

  it "compares function types" do
    ft1 = Awsm::Types::FuncType.new([Awsm::Types::ValueType::I32], [Awsm::Types::ValueType::I32])
    ft2 = Awsm::Types::FuncType.new([Awsm::Types::ValueType::I32], [Awsm::Types::ValueType::I32])
    ft3 = Awsm::Types::FuncType.new([Awsm::Types::ValueType::I64], [Awsm::Types::ValueType::I32])

    ft1.should eq(ft2)
    ft1.should_not eq(ft3)
  end
end

describe Awsm::Types::Limits do
  it "creates limits with min only" do
    limits = Awsm::Types::Limits.new(10_u32)
    limits.min.should eq(10_u32)
    limits.max.should be_nil
  end

  it "creates limits with min and max" do
    limits = Awsm::Types::Limits.new(10_u32, 100_u32)
    limits.min.should eq(10_u32)
    limits.max.should eq(100_u32)
  end
end

describe Awsm::Types::MemType do
  it "creates memory type" do
    mem_type = Awsm::Types::MemType.new(Awsm::Types::Limits.new(1_u32, 10_u32))
    mem_type.limits.min.should eq(1_u32)
    mem_type.limits.max.should eq(10_u32)
    mem_type.shared?.should be_false
    mem_type.to_s.should eq("1 10")
  end

  it "only matches a memory that is shared the same way" do
    types = Awsm::Types::TypeRegistry.new.resolve(Awsm::Types::TypeSection.new)
    limits = Awsm::Types::Limits.new(1, 10)
    shared = Awsm::Types::MemType.new(limits, shared: true)
    shared.to_s.should eq("1 10 shared")
    types.matches?(shared, shared).should be_true
    types.matches?(shared, Awsm::Types::MemType.new(limits)).should be_false
    types.matches?(Awsm::Types::MemType.new(limits), shared).should be_false
  end
end

describe Awsm::Types::TableType do
  it "creates table type" do
    table_type = Awsm::Types::TableType.new(
      Awsm::Types::Limits.new(1_u32, 10_u32),
      Awsm::Types::ValueType::FuncRef
    )
    table_type.limits.min.should eq(1_u32)
    table_type.elem_type.should eq(Awsm::Types::ValueType::FuncRef)
  end
end

describe Awsm::Types::GlobalType do
  it "creates immutable global type" do
    global_type = Awsm::Types::GlobalType.new(Awsm::Types::ValueType::I32, false)
    global_type.value_type.should eq(Awsm::Types::ValueType::I32)
    global_type.mutable.should be_false
  end

  it "creates mutable global type" do
    global_type = Awsm::Types::GlobalType.new(Awsm::Types::ValueType::I64, true)
    global_type.value_type.should eq(Awsm::Types::ValueType::I64)
    global_type.mutable.should be_true
  end
end
