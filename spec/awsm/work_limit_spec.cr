require "../spec_helper"
require "wait_group"

# Runs the fibers of a spec on one thread, so that they take turns.
private def on_one_thread(&block : -> T) : T forall T
  result = Channel(T | Exception).new(1)
  Fiber::ExecutionContext::Concurrent.new("work").spawn do
    result.send(block.call)
  rescue ex
    result.send(ex)
  end
  outcome = result.receive
  outcome.is_a?(Exception) ? raise(outcome) : outcome
end

private def work(amount : Int32) : Nil
  amount.times { Awsm::Work.spend(1) }
end

describe Awsm::WorkLimit do
  it "counts work" do
    limit = Awsm::WorkLimit.new
    limit.maximum.should be_nil
    limit.apply { work(50_000); 7 }.should eq 7
    limit.used.should eq 50_000
    limit.apply { work(1) }
    limit.used.should eq 50_001
    work(100)
    limit.used.should eq 50_001
  end

  it "stops when the maximum is exceeded" do
    limit = Awsm::WorkLimit.new(30_000_u64)
    limit.maximum.should eq 30_000
    limit.apply { work(30_000) }
    limit.used.should eq 30_000
    steps = 0
    expect_raises(Awsm::Error::WorkLimitExceeded, "30000") do
      limit.apply { 10.times { work(1); steps += 1 } }
    end
    steps.should eq 0
    # That says nothing about what comes after the block.
    work(100_000)
  end

  it "notices a small excess at the end" do
    limit = Awsm::WorkLimit.new(10_u64)
    expect_raises(Awsm::Error::WorkLimitExceeded) { limit.apply { Awsm::Work.spend(11) } }
  end

  it "adds up what many fibers do" do
    limit = Awsm::WorkLimit.new
    context = Fiber::ExecutionContext::Parallel.new("work", 4)
    group = WaitGroup.new(8)
    8.times do
      context.spawn { limit.apply { work(45_000) }; group.done }
    end
    group.wait
    limit.used.should eq 8 * 45_000
  end

  it "stops when interrupted by another fiber" do
    limit = Awsm::WorkLimit.new
    limit.interrupted?.should be_false
    expect_raises(Awsm::Error::WorkInterrupted) do
      on_one_thread do
        spawn { limit.interrupt }
        limit.apply { loop { work(1) } }
      end
    end
    limit.interrupted?.should be_true
    expect_raises(Awsm::Error::WorkInterrupted) { limit.apply { raise "not reached" } }
  end

  it "stops when interrupted by another thread" do
    limit = Awsm::WorkLimit.new
    context = Fiber::ExecutionContext::Isolated.new("interrupt") do
      while limit.used == 0
        Intrinsics.pause
      end
      limit.interrupt
    end
    expect_raises(Awsm::Error::WorkInterrupted) { limit.apply { loop { work(1) } } }
    context.wait
  end

  it "keeps limits that were in effect" do
    outer = Awsm::WorkLimit.new(100_000_u64)
    inner = Awsm::WorkLimit.new
    expect_raises(Awsm::Error::WorkLimitExceeded, "100000") do
      outer.apply do
        inner.apply { work(60_000) }
        outer.used.should eq 60_000
        inner.apply { work(60_000) }
      end
    end

    outer = Awsm::WorkLimit.new
    outer.apply do
      expect_raises(Awsm::Error::WorkLimitExceeded, "10 ") { Awsm::WorkLimit.new(10_u64).apply { work(11) } }
      outer.interrupt
      expect_raises(Awsm::Error::WorkInterrupted) { inner.apply { } }
      expect_raises(Awsm::Error::WorkInterrupted) { work(100_000) }
    end rescue nil
  end

  it "counts once within itself" do
    limit = Awsm::WorkLimit.new
    limit.apply do
      work(5)
      limit.apply { work(100) }
      work(5)
    end
    limit.used.should eq 110

    other = Awsm::WorkLimit.new
    limit.apply { other.apply { limit.apply { other.apply { work(10) } } } }
    limit.used.should eq 120
    other.used.should eq 10
  end

  it "keeps counting after an error in the block" do
    limit = Awsm::WorkLimit.new
    expect_raises(ArgumentError) { limit.apply { work(30_000); raise ArgumentError.new } }
    limit.used.should eq 30_000
  end
end
