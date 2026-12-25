module Awsm
  # Bounds how much work it may take to load modules and components, and lets
  # others stop it.
  #
  # Decoding, validating, optimizing and compiling in the block of `#apply` count.
  # They also let other fibers run regularly.
  #
  # ```
  # limit = Awsm::WorkLimit.new(50_000_000)
  # spawn do
  #   sleep 5.seconds
  #   limit.interrupt
  # end
  # # Raises Error::WorkLimitExceeded or Error::WorkInterrupted.
  # mod = limit.apply { Awsm::Binary::Parser.parse(bytes) }
  # ```
  #
  # A unit of work is about what one instruction takes in one step, such as decoding
  # or validating it. Loading a megabyte of ordinary code takes about a million, and
  # compiling all of it two million more, which is done in a fraction of a second.
  # The numbers can change with every version.
  class WorkLimit
    # Work that may be done, or nil for any amount.
    getter maximum : UInt64?

    @used = Atomic(UInt64).new(0_u64)
    @interrupted = Atomic(Bool).new(false)

    def initialize(@maximum : UInt64? = nil)
    end

    # Work done so far. What is still going on may be missing.
    def used : UInt64
      @used.get
    end

    # Stops the work, now and later. Can be called from any fiber or thread.
    def interrupt : Nil
      @interrupted.set(true)
    end

    # Whether `#interrupt` was called.
    def interrupted? : Bool
      @interrupted.get
    end

    # Runs the block, whose work counts. Limits that were already in effect stay
    # so. Several fibers can use one limit at the same time.
    #
    # Raises `Error::WorkLimitExceeded` or `Error::WorkInterrupted` when the block
    # has to stop.
    def apply(& : -> T) : T forall T
      apply(maximum) { yield }
    end

    # :nodoc:
    # Like `#apply` with another maximum for all that was ever done.
    def apply(maximum : UInt64?, & : -> T) : T forall T
      fiber = Fiber.current
      outer = fiber.awsm_work
      fiber.awsm_work = work = Work.new(self, maximum, outer)
      begin
        work.start
        result = yield
        work.finish
        result
      ensure
        fiber.awsm_work = outer
        # What failed took work too.
        work.settle
      end
    end

    protected def add(amount : UInt64) : Nil
      @used.add(amount)
    end
  end

  # :nodoc:
  #
  # Counts the work of one fiber for a `WorkLimit`.
  class Work
    # Units between chances for other fibers to run: some milliseconds.
    SLICE = 20_000_i64

    # What work counts for on this fiber, if for anything. To be looked up once by
    # everything that has much to do.
    def self.current? : Work?
      Fiber.current.awsm_work
    end

    # Counts work that is not part of something larger.
    def self.spend(amount : Int) : Nil
      current?.try(&.spend(amount))
    end

    # Work that may be done before looking again.
    @left = 0_i64
    @granted = 0_i64

    protected def initialize(@limit : WorkLimit, @maximum : UInt64?, @outer : Work?)
    end

    # Accounts for work that is about to be done. May let other fibers run, so the
    # caller must not hold a lock.
    @[AlwaysInline]
    def spend(amount : Int) : Nil
      @left &-= amount
      pause if @left < 0
    end

    protected def start : Nil
      check
      grant
    end

    protected def finish : Nil
      settle
      check
    end

    private def pause : Nil
      settle
      check
      Fiber.yield
      check
      grant
    end

    # Counts the work done since the last `grant`.
    protected def settle : Nil
      add((@granted &- @left).to_u64!)
      @granted = @left = 0_i64
    end

    # Counts work for every limit in effect, but only once for each.
    private def add(amount : UInt64) : Nil
      work = self
      while work
        limit = work.limit
        limit.add(amount) unless work.outer.try(&.for?(limit))
        work = work.outer
      end
    end

    protected getter limit : WorkLimit
    protected getter outer : Work?

    protected def for?(limit : WorkLimit) : Bool
      @limit.same?(limit) || !!@outer.try(&.for?(limit))
    end

    protected def check : Nil
      raise Error::WorkInterrupted.new if @limit.interrupted?
      if maximum = @maximum
        raise Error::WorkLimitExceeded.new(maximum) if @limit.used > maximum
      end
      @outer.try(&.check)
    end

    private def grant : Nil
      @granted = @left = Math.min(SLICE.to_u64, remaining).to_i64
    end

    protected def remaining : UInt64
      own = @maximum.try { |maximum| maximum - Math.min(maximum, @limit.used) } || UInt64::MAX
      outer = @outer
      outer ? Math.min(own, outer.remaining) : own
    end
  end
end

class Fiber
  # :nodoc:
  # What the work of this fiber counts for.
  property awsm_work : Awsm::Work?
end
