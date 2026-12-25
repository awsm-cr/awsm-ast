require "./provisional_encoding"

module Awsm::AST
  # What a `WaitQueueOpcode` compares before it waits.
  enum WaitPlace
    Global
    Table
    Struct
    Array
    Memory
  end

  # Instructions for managed wait queues, which are behind the `0xFE` prefix. From
  # the shared-everything-threads proposal. Some of the numbers are only
  # provisional, see `ProvisionalEncoding`.
  enum WaitQueueOpcode : UInt32
    StructWait      = 0x05
    WaitqueueNotify = 0x06
    WaitqueueNew    = 0x07
    ArrayWait       = 0x08
    GlobalWait      = ProvisionalEncoding::GLOBAL_WAIT
    TableWait       = ProvisionalEncoding::TABLE_WAIT
    MemoryWait32    = ProvisionalEncoding::MEMORY_WAIT32
    MemoryWait64    = ProvisionalEncoding::MEMORY_WAIT64

    # Where the value is that a thread compares before it waits, or `nil` if the
    # instruction does not wait.
    def place : WaitPlace?
      case self
      in WaitqueueNew, WaitqueueNotify then nil
      in StructWait                    then WaitPlace::Struct
      in ArrayWait                     then WaitPlace::Array
      in GlobalWait                    then WaitPlace::Global
      in TableWait                     then WaitPlace::Table
      in MemoryWait32, MemoryWait64    then WaitPlace::Memory
      end
    end

    # Text format name, for example `"struct.wait"`.
    def to_name : String
      WAIT_QUEUE_OPCODE_NAMES[self]
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : WaitQueueOpcode?
      WAIT_QUEUE_OPCODE_NAMES_INDEX[name]?
    end
  end

  private WAIT_QUEUE_OPCODE_NAMES = WaitQueueOpcode.values.to_h { |opcode| {opcode, opcode.to_s.underscore.gsub('_', '.')} }

  private WAIT_QUEUE_OPCODE_NAMES_INDEX = WAIT_QUEUE_OPCODE_NAMES.invert
end
