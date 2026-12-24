require "../../spec_helper"

private alias T = Awsm::Types
private alias Abstract = Awsm::Types::AbstractHeapType

private def func(params = [] of T::ValueType, results = [] of T::ValueType) : T::FuncType
  T::FuncType.new(params, results)
end

private def struct_type(*fields : T::ValueType, mutable = false) : T::StructType
  T::StructType.new(fields.to_a.map { |f| T::FieldType.new(f, mutable) })
end

private def resolve(types : T::TypeSection, registry = T::TypeRegistry.new) : T::ResolvedTypes
  registry.resolve(types)
end

describe Awsm::Types::TypeRegistry do
  it "gives structurally equal groups one identity across modules" do
    registry = T::TypeRegistry.new
    # (type (func)) (rec (type (struct (field (ref 1)))) (type (func)))
    first = T::TypeSection.new
    first << func
    first.add_group([T::SubType.new(struct_type(T::ValueType.ref(1_u32, false))), T::SubType.new(func)])
    # The same group at another index.
    second = T::TypeSection.new
    second.add_group([T::SubType.new(struct_type(T::ValueType.ref(0_u32, false))), T::SubType.new(func)])

    a = registry.resolve(first)
    b = registry.resolve(second)
    a[1].should be(b[0])
    a[2].should be(b[1])
    a[0].should_not be(a[2])
    registry.size.should eq(3)
  end

  it "distinguishes references into the group from references out of it" do
    types = T::TypeSection.new
    types << struct_type(T::ValueType.ref(0_u32))
    types << struct_type(T::ValueType.ref(0_u32))
    types << struct_type(T::ValueType.ref(2_u32))
    resolved = resolve(types)
    resolved[0].should be(resolved[2])
    resolved[0].should_not be(resolved[1])
  end

  it "follows declared supertypes" do
    types = T::TypeSection.new
    types << T::SubType.new(struct_type(T::ValueType::I32), final: false)
    types << T::SubType.new(struct_type(T::ValueType::I32, T::ValueType::I64), final: false, super_types: [0_u32])
    types << T::SubType.new(struct_type(T::ValueType::I32, T::ValueType::I64, T::ValueType::F32), super_types: [1_u32])
    types << T::SubType.new(struct_type(T::ValueType::I32))
    resolved = resolve(types)
    resolved[2].subtype_of?(resolved[0]).should be_true
    resolved[0].subtype_of?(resolved[2]).should be_false
    resolved[3].subtype_of?(resolved[0]).should be_false
    resolved[2].depth.should eq(2)
    resolved[2].supertypes.should eq([resolved[0], resolved[1], resolved[2]])
    resolved[2].subtype_of?(Abstract::Eq).should be_true
    resolved[2].subtype_of?(Abstract::Func).should be_false
  end

  it "rejects invalid definitions and stays usable" do
    registry = T::TypeRegistry.new
    base = T::SubType.new(struct_type(T::ValueType::I32), final: false)
    {
      [T::SubType.new(struct_type(T::ValueType::I32)), T::SubType.new(struct_type(T::ValueType::I32), super_types: [0_u32])],
      [base, T::SubType.new(struct_type(T::ValueType::I64), super_types: [0_u32])],
      [base, T::SubType.new(func, super_types: [0_u32])],
      [base, base, T::SubType.new(struct_type(T::ValueType::I32), super_types: [0_u32, 1_u32])],
      [T::SubType.new(struct_type(T::ValueType::I32), super_types: [0_u32])],
      [T::SubType.new(func([T::ValueType.ref(9_u32)]))],
      [T::SubType.new(func([] of T::ValueType, [T::ValueType.ref(9_u32)]))],
      [T::SubType.new(T::ArrayType.new(T::FieldType.new(T::ValueType.ref(9_u32))))],
    }.each do |definitions|
      types = T::TypeSection.new
      definitions.each { |type| types << type }
      expect_raises(Awsm::Error::ValidationError) { registry.resolve(types) }
      expect_raises(Awsm::Error::ValidationError) { registry.resolve(types) }
    end
  end

  it "limits the depth of the hierarchy" do
    types = T::TypeSection.new
    types << T::SubType.new(T::StructType.new, final: false)
    T::TypeRegistry::MAX_SUBTYPE_DEPTH.times do |i|
      types << T::SubType.new(T::StructType.new, final: false, super_types: [i.to_u32])
    end
    resolve(types).last.depth.should eq(63)
    types << T::SubType.new(T::StructType.new, final: false, super_types: [63_u32])
    expect_raises(Awsm::Error::ValidationError, "deeper") { resolve(types) }
  end

  it "resolves concurrently to the same identities" do
    registry = T::TypeRegistry.new
    results = Channel(Array(UInt32)).new
    8.times do
      spawn do
        types = T::TypeSection.new
        50.times { |i| types << func(Array.new(i) { T::ValueType::I32 }) }
        results.send(registry.resolve(types).map(&.id))
      end
    end
    Array.new(8) { results.receive }.uniq!.size.should eq(1)
    registry.size.should eq(50)
  end
end

describe Awsm::Types::ResolvedTypes do
  it "matches references" do
    types = T::TypeSection.new
    types << func
    types << T::ArrayType.new(T::FieldType.new(T::PackedType::I8, true))
    resolved = resolve(types)
    function = T::ValueType.ref(0_u32, false)
    array = T::ValueType.ref(1_u32, false)

    resolved.matches?(function, T::ValueType::FuncRef).should be_true
    resolved.matches?(T::ValueType::FuncRef, function).should be_false
    resolved.matches?(array, T::ValueType::EqRef).should be_true
    resolved.matches?(array, T::ValueType::StructRef).should be_false
    resolved.matches?(T::ValueType::NullFuncRef, T::ValueType.ref(0_u32)).should be_true
    resolved.matches?(T::ValueType::NullFuncRef, function).should be_false
    resolved.matches?(T::ValueType::NullRef, T::ValueType.ref(0_u32)).should be_false
    resolved.matches?(T::ValueType::I31Ref, T::ValueType::AnyRef).should be_true
    resolved.matches?(T::ValueType::ExternRef, T::ValueType::AnyRef).should be_false
    resolved.matches?(T::ValueType::I32, T::ValueType::I64).should be_false
    resolved.matches?(T::ValueType.bottom, T::ValueType::I64).should be_true
    resolved.matches?(T::ValueType.ref(T::HeapType.bottom, false), array).should be_true
    resolved.matches?(array, T::ValueType.ref(T::HeapType.bottom)).should be_false
  end

  it "matches external types" do
    types = T::TypeSection.new
    types << func([T::ValueType::I32])
    types << func
    resolved = resolve(types)
    other = resolve(types)
    limits = T::Limits.new(2, 5)
    resolved.matches?(T::MemType.new(limits), T::MemType.new(T::Limits.new(1, 6))).should be_true
    resolved.matches?(T::MemType.new(limits), T::MemType.new(T::Limits.new(1, 4))).should be_false
    resolved.matches?(T::MemType.new(T::Limits.new(2)), T::MemType.new(limits)).should be_false
    resolved.matches?(T::MemType.new(limits), T::MemType.new(T::Limits.new(1, memory64: true))).should be_false
    table = T::TableType.new(limits, T::ValueType::FuncRef)
    resolved.matches?(table, table).should be_true
    resolved.matches?(table, T::TableType.new(limits, T::ValueType::ExternRef)).should be_false
    constant = T::GlobalType.new(T::ValueType.ref(0_u32), false)
    resolved.matches?(constant, T::GlobalType.new(T::ValueType::FuncRef, false)).should be_true
    mutable = T::GlobalType.new(T::ValueType.ref(0_u32), true)
    resolved.matches?(mutable, T::GlobalType.new(T::ValueType::FuncRef, true)).should be_false
    resolved.matches?(mutable, constant).should be_false
    resolved.matches?(T::TagType.new(0_u32), T::TagType.new(1_u32)).should be_false
    resolved.matches?(T::TagType.new(0_u32), T::TagType.new(0_u32)).should be_true
    # `other` stems from a different registry, so nothing concrete is shared.
    resolved.matches?(T::TagType.new(0_u32), T::TagType.new(0_u32), other).should be_false
  end

  it "treats mutable fields as invariant and functions as contravariant" do
    types = T::TypeSection.new
    resolved = resolve(types)
    constant = T::FieldType.new(T::ValueType::EqRef)
    mutable = T::FieldType.new(T::ValueType::EqRef, true)
    resolved.matches?(constant, T::FieldType.new(T::ValueType::AnyRef)).should be_true
    resolved.matches?(mutable, T::FieldType.new(T::ValueType::AnyRef, true)).should be_false
    resolved.matches?(T::FieldType.new(T::PackedType::I8), T::FieldType.new(T::PackedType::I16)).should be_false
    narrow = func([T::ValueType::AnyRef], [T::ValueType::EqRef])
    wide = func([T::ValueType::EqRef], [T::ValueType::AnyRef])
    resolved.matches?(narrow.as(T::CompositeType), wide.as(T::CompositeType)).should be_true
    resolved.matches?(wide.as(T::CompositeType), narrow.as(T::CompositeType)).should be_false
  end
end
