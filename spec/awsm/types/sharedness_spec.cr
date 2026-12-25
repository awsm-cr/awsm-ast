require "../../spec_helper"

private alias T = Awsm::Types
private alias Abstract = Awsm::Types::AbstractHeapType
private alias Shared = Awsm::Types::Sharedness

private def heap(type : Abstract, sharedness : Shared = Shared::Shared) : T::HeapType
  T::HeapType.abstract(type, sharedness)
end

private def struct_type(*fields : T::ValueType) : T::StructType
  T::StructType.new(fields.to_a.map { |field| T::FieldType.new(field) })
end

private def shared(type : T::CompositeType, final = true, super_types = [] of UInt32) : T::SubType
  T::SubType.new(type, final, super_types, shared: true)
end

private def resolve(*types : T::SubType) : T::ResolvedTypes
  section = T::TypeSection.new
  types.each { |type| section << type }
  T::TypeRegistry.new.resolve(section)
end

describe Awsm::Types::Sharedness do
  it "keeps abstract types and their sharedness apart" do
    Abstract.each do |type|
      Shared.each do |sharedness|
        heap_type = heap(type, sharedness)
        heap_type.abstract_type.should eq(type)
        heap_type.sharedness.should eq(sharedness)
        heap_type.abstract?.should be_true
      end
    end
    T::HeapType.bottom.sharedness.should eq(Shared::Either)
    T::HeapType.concrete(1_u32).sharedness.should be_nil
  end

  it "prints shared types" do
    T::ValueType.ref(Abstract::Any, sharedness: Shared::Shared).to_s.should eq("(ref null (shared any))")
    T::RefType.new(Abstract::I31, false, Shared::Shared).to_s.should eq("(ref (shared i31))")
    heap(Abstract::Eq, Shared::Either).to_s.should eq("(shared? eq)")
    shared(struct_type(T::ValueType::I32)).to_s.should eq("shared struct [i32]")
    T::GlobalType.new(T::ValueType::I32, true, shared: true).to_s.should eq("(shared mut i32)")
    T::GlobalType.new(T::ValueType::I32, false, shared: true).to_s.should eq("(shared i32)")
    T::GlobalType.new(T::ValueType::I32, true, thread_local: true).to_s.should eq("(thread_local mut i32)")
    T::GlobalType.new(T::ValueType::I32, false, thread_local: true).to_s.should eq("(thread_local i32)")
    T::ValueType.ref(Abstract::WaitQueue, false, Shared::Shared).to_s.should eq("(ref (shared waitqueue))")
    T::TableType.new(T::Limits.new(1), T::ValueType::FuncRef, shared: true).to_s.should eq("shared 1 funcref")
  end

  it "does not let a global be both shared and thread-local" do
    expect_raises(Awsm::Error::ValidationError, "either shared or thread-local") do
      T::GlobalType.new(T::ValueType::I32, true, shared: true, thread_local: true)
    end
  end

  it "keeps wait queues in a hierarchy of their own" do
    Abstract::NoWaitQueue.subtype_of?(Abstract::WaitQueue).should be_true
    Abstract::WaitQueue.subtype_of?(Abstract::NoWaitQueue).should be_false
    Abstract::WaitQueue.subtype_of?(Abstract::Any).should be_false
    Abstract::None.subtype_of?(Abstract::WaitQueue).should be_false
    Abstract::WaitQueue.top.should eq(Abstract::WaitQueue)
    Abstract::WaitQueue.bottom.should eq(Abstract::NoWaitQueue)
    Abstract::NoWaitQueue.bottom?.should be_true
    # As V8 and Binaryen encode them.
    T::ValueType::WaitQueueRef.to_byte.should eq(0x5C)
    T::ValueType.from_byte(0x5B_u8).to_s.should eq("nullwaitqueueref")
    Abstract.from_wat("waitqueue").should eq(Abstract::WaitQueue)
  end

  it "has no one-byte encoding" do
    expect_raises(Awsm::Error::ParseError) { T::ValueType.ref(Abstract::Any, sharedness: Shared::Shared).to_byte }
  end

  it "never relates shared and unshared types" do
    types = resolve(T::SubType.new(T::StructType.new), shared(T::StructType.new))
    types[0].should_not be(types[1])
    types[1].shared?.should be_true
    types.sharedness(T::HeapType.concrete(1_u32)).should eq(Shared::Shared)
    types.matches?(heap(Abstract::I31), heap(Abstract::Any)).should be_true
    types.matches?(heap(Abstract::I31), heap(Abstract::Any, Shared::Unshared)).should be_false
    types.matches?(heap(Abstract::I31, Shared::Either), heap(Abstract::Any)).should be_true
    types.matches?(T::HeapType.concrete(1_u32), heap(Abstract::Struct)).should be_true
    types.matches?(T::HeapType.concrete(0_u32), heap(Abstract::Struct)).should be_false
    types.matches?(heap(Abstract::None), T::HeapType.concrete(1_u32)).should be_true
    types.matches?(heap(Abstract::None), T::HeapType.concrete(0_u32)).should be_false
    types.shareable?(T::ValueType::V128).should be_true
    types.shareable?(T::ValueType.ref(1_u32)).should be_true
    types.shareable?(T::ValueType::AnyRef).should be_false
  end

  it "distinguishes shared globals and tables" do
    types = T::TypeRegistry.new.resolve(T::TypeSection.new)
    limits = T::Limits.new(1)
    element = T::ValueType.ref(Abstract::Func, sharedness: Shared::Shared)
    types.matches?(T::TableType.new(limits, element, true), T::TableType.new(limits, element, true)).should be_true
    types.matches?(T::TableType.new(limits, element, true), T::TableType.new(limits, element)).should be_false
    i32 = T::ValueType::I32
    types.matches?(T::GlobalType.new(i32, true, true), T::GlobalType.new(i32, true, true)).should be_true
    types.matches?(T::GlobalType.new(i32, true, thread_local: true), T::GlobalType.new(i32, true, thread_local: true)).should be_true
    {T::GlobalType.new(i32, true), T::GlobalType.new(i32, true, shared: true)}.each do |other|
      types.matches?(T::GlobalType.new(i32, true, thread_local: true), other).should be_false
      types.matches?(other, T::GlobalType.new(i32, true, thread_local: true)).should be_false
    end
    types.matches?(T::GlobalType.new(i32, true, true), T::GlobalType.new(i32, true)).should be_false
  end

  it "requires shared types to contain shared types and to extend them" do
    expect_raises(Awsm::Error::ValidationError, "shared types only") { resolve(shared(struct_type(T::ValueType::AnyRef))) }
    expect_raises(Awsm::Error::ValidationError, "shared types only") do
      resolve(T::SubType.new(T::StructType.new), shared(struct_type(T::ValueType.ref(0_u32))))
    end
    # Types can contain ones that follow in their group.
    resolve(shared(struct_type(T::ValueType.ref(0_u32)))).size.should eq(1)
    expect_raises(Awsm::Error::ValidationError, "does not match its supertype") do
      resolve(T::SubType.new(T::StructType.new, final: false), shared(T::StructType.new, super_types: [0_u32]))
    end
  end

  it "does not take shared functions for what a signature stands for" do
    types = Awsm::Types::TypeSection.new
    func = Awsm::Types::FuncType.new([Awsm::Types::ValueType::I32], [] of Awsm::Types::ValueType)
    types << Awsm::Types::SubType.new(func, shared: true)
    types.index_of(func).should be_nil
    types.intern(func).should eq 1
  end
end
