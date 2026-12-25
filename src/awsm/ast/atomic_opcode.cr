module Awsm::AST
  # What an atomic instruction does, whatever the width of its access.
  enum AtomicOperation
    Notify
    Wait
    Fence
    # Tells the processor that the thread is waiting in a loop.
    Pause
    # Makes everything written so far visible before a reference to it.
    Publish
    Load
    Store
    Add
    Sub
    And
    Or
    Xor
    Xchg
    Cmpxchg

    # Whether it reads a value, combines it with an operand and writes the
    # result back in one step.
    def read_modify_write? : Bool
      value >= Add.value
    end
  end

  # Instructions behind the `0xFE` prefix: accesses to memory that other threads
  # may share, and waiting for them.
  enum AtomicOpcode : UInt32
    MemoryAtomicNotify = 0x00
    MemoryAtomicWait32 = 0x01
    MemoryAtomicWait64 = 0x02
    AtomicFence        = 0x03
    # From the shared-everything-threads proposal.
    Pause = 0x04
    # From the shared-everything-threads proposal.
    Publish                = 0x0F
    I32AtomicLoad          = 0x10
    I64AtomicLoad          = 0x11
    I32AtomicLoad8U        = 0x12
    I32AtomicLoad16U       = 0x13
    I64AtomicLoad8U        = 0x14
    I64AtomicLoad16U       = 0x15
    I64AtomicLoad32U       = 0x16
    I32AtomicStore         = 0x17
    I64AtomicStore         = 0x18
    I32AtomicStore8        = 0x19
    I32AtomicStore16       = 0x1A
    I64AtomicStore8        = 0x1B
    I64AtomicStore16       = 0x1C
    I64AtomicStore32       = 0x1D
    I32AtomicRmwAdd        = 0x1E
    I64AtomicRmwAdd        = 0x1F
    I32AtomicRmw8AddU      = 0x20
    I32AtomicRmw16AddU     = 0x21
    I64AtomicRmw8AddU      = 0x22
    I64AtomicRmw16AddU     = 0x23
    I64AtomicRmw32AddU     = 0x24
    I32AtomicRmwSub        = 0x25
    I64AtomicRmwSub        = 0x26
    I32AtomicRmw8SubU      = 0x27
    I32AtomicRmw16SubU     = 0x28
    I64AtomicRmw8SubU      = 0x29
    I64AtomicRmw16SubU     = 0x2A
    I64AtomicRmw32SubU     = 0x2B
    I32AtomicRmwAnd        = 0x2C
    I64AtomicRmwAnd        = 0x2D
    I32AtomicRmw8AndU      = 0x2E
    I32AtomicRmw16AndU     = 0x2F
    I64AtomicRmw8AndU      = 0x30
    I64AtomicRmw16AndU     = 0x31
    I64AtomicRmw32AndU     = 0x32
    I32AtomicRmwOr         = 0x33
    I64AtomicRmwOr         = 0x34
    I32AtomicRmw8OrU       = 0x35
    I32AtomicRmw16OrU      = 0x36
    I64AtomicRmw8OrU       = 0x37
    I64AtomicRmw16OrU      = 0x38
    I64AtomicRmw32OrU      = 0x39
    I32AtomicRmwXor        = 0x3A
    I64AtomicRmwXor        = 0x3B
    I32AtomicRmw8XorU      = 0x3C
    I32AtomicRmw16XorU     = 0x3D
    I64AtomicRmw8XorU      = 0x3E
    I64AtomicRmw16XorU     = 0x3F
    I64AtomicRmw32XorU     = 0x40
    I32AtomicRmwXchg       = 0x41
    I64AtomicRmwXchg       = 0x42
    I32AtomicRmw8XchgU     = 0x43
    I32AtomicRmw16XchgU    = 0x44
    I64AtomicRmw8XchgU     = 0x45
    I64AtomicRmw16XchgU    = 0x46
    I64AtomicRmw32XchgU    = 0x47
    I32AtomicRmwCmpxchg    = 0x48
    I64AtomicRmwCmpxchg    = 0x49
    I32AtomicRmw8CmpxchgU  = 0x4A
    I32AtomicRmw16CmpxchgU = 0x4B
    I64AtomicRmw8CmpxchgU  = 0x4C
    I64AtomicRmw16CmpxchgU = 0x4D
    I64AtomicRmw32CmpxchgU = 0x4E

    # What the instruction does.
    def operation : AtomicOperation
      case self
      when .memory_atomic_notify?                         then AtomicOperation::Notify
      when .memory_atomic_wait32?, .memory_atomic_wait64? then AtomicOperation::Wait
      when .atomic_fence?                                 then AtomicOperation::Fence
      when .pause?                                        then AtomicOperation::Pause
      when .publish?                                      then AtomicOperation::Publish
      else                                                     AtomicOperation.new(AtomicOperation::Load.value + group)
      end
    end

    # The type of the value read or written, or compared by a wait. Counts how
    # many waiters to wake for `memory.atomic.notify`.
    def value_type : Types::ValueType
      case self
      when .memory_atomic_notify?, .memory_atomic_wait32?, .atomic_fence?, .pause?, .publish? then Types::ValueType::I32
      when .memory_atomic_wait64?                                                             then Types::ValueType::I64
      else                                                                                         width.in?(0, 2, 3) ? Types::ValueType::I32 : Types::ValueType::I64
      end
    end

    # Number of bytes accessed, to which the address has to be aligned. `nil`
    # for `atomic.fence`, `pause` and `publish`.
    def access_size : Int32?
      case self
      when .memory_atomic_notify?, .memory_atomic_wait32? then 4
      when .memory_atomic_wait64?                         then 8
      when .atomic_fence?, .pause?, .publish?             then nil
      else                                                     ACCESS_SIZES[width]
      end
    end

    # Text format name, for example `"i32.atomic.rmw8.add_u"`.
    def to_name : String
      ATOMIC_OPCODE_NAMES[self]
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : AtomicOpcode?
      ATOMIC_OPCODE_NAMES_INDEX[name]?
    end

    # Every operation comes in the same seven widths, in the same order: all of
    # an `i32` and an `i64`, then 8 and 16 bits of an `i32`, and 8, 16 and 32
    # bits of an `i64`.
    private def width : UInt32
      (value - I32AtomicLoad.value) % 7
    end

    private def group : UInt32
      (value - I32AtomicLoad.value) // 7
    end
  end

  private ACCESS_SIZES = {4, 8, 1, 2, 1, 2, 4}

  private ATOMIC_OPCODE_NAMES = AtomicOpcode.values.to_h do |opcode|
    # `I32AtomicRmw8AddU` is `i32.atomic.rmw8.add_u`.
    words = opcode.to_s.underscore.split('_')
    unsigned = words.pop if words.last == "u"
    name = words.join('.')
    {opcode, unsigned ? "#{name}_u" : name}
  end

  private ATOMIC_OPCODE_NAMES_INDEX = ATOMIC_OPCODE_NAMES.invert
end
