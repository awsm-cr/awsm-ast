module Awsm::AST
  # How an atomic access is ordered relative to accesses by other threads. Each
  # member's value is its binary encoding.
  enum MemoryOrdering : UInt8
    # There is one order of all accesses with this ordering that every thread
    # agrees on.
    SeqCst = 0
    # A read sees everything that the thread it reads from did before the write.
    AcqRel = 1

    # Text format keyword.
    def to_wat : String
      seq_cst? ? "seqcst" : "acqrel"
    end
  end

  # What an `AtomicObjectOpcode` accesses.
  enum AtomicPlace
    Global
    Table
    Struct
    Array
  end

  # Atomic accesses to globals, tables, structs and arrays, which are behind the
  # `0xFE` prefix like those to memory. From the shared-everything-threads
  # proposal.
  enum AtomicObjectOpcode : UInt32
    GlobalAtomicGet        = 0x4F
    GlobalAtomicSet        = 0x50
    GlobalAtomicRmwAdd     = 0x51
    GlobalAtomicRmwSub     = 0x52
    GlobalAtomicRmwAnd     = 0x53
    GlobalAtomicRmwOr      = 0x54
    GlobalAtomicRmwXor     = 0x55
    GlobalAtomicRmwXchg    = 0x56
    GlobalAtomicRmwCmpxchg = 0x57
    TableAtomicGet         = 0x58
    TableAtomicSet         = 0x59
    TableAtomicRmwXchg     = 0x5A
    TableAtomicRmwCmpxchg  = 0x5B
    StructAtomicGet        = 0x5C
    StructAtomicGetS       = 0x5D
    StructAtomicGetU       = 0x5E
    StructAtomicSet        = 0x5F
    StructAtomicRmwAdd     = 0x60
    StructAtomicRmwSub     = 0x61
    StructAtomicRmwAnd     = 0x62
    StructAtomicRmwOr      = 0x63
    StructAtomicRmwXor     = 0x64
    StructAtomicRmwXchg    = 0x65
    StructAtomicRmwCmpxchg = 0x66
    ArrayAtomicGet         = 0x67
    ArrayAtomicGetS        = 0x68
    ArrayAtomicGetU        = 0x69
    ArrayAtomicSet         = 0x6A
    ArrayAtomicRmwAdd      = 0x6B
    ArrayAtomicRmwSub      = 0x6C
    ArrayAtomicRmwAnd      = 0x6D
    ArrayAtomicRmwOr       = 0x6E
    ArrayAtomicRmwXor      = 0x6F
    ArrayAtomicRmwXchg     = 0x70
    ArrayAtomicRmwCmpxchg  = 0x71

    # What the instruction accesses.
    def place : AtomicPlace
      case self
      when .<=(GlobalAtomicRmwCmpxchg) then AtomicPlace::Global
      when .<=(TableAtomicRmwCmpxchg)  then AtomicPlace::Table
      when .<=(StructAtomicRmwCmpxchg) then AtomicPlace::Struct
      else                                  AtomicPlace::Array
      end
    end

    # What the instruction does.
    def operation : AtomicOperation
      ATOMIC_OBJECT_OPERATIONS[to_name.split('.').last]
    end

    # Whether it extends an 8 or 16-bit number, and if so, whether with its sign.
    def signed? : Bool?
      case self
      when .struct_atomic_get_s?, .array_atomic_get_s? then true
      when .struct_atomic_get_u?, .array_atomic_get_u? then false
      end
    end

    # Text format name, for example `"struct.atomic.rmw.add"`.
    def to_name : String
      ATOMIC_OBJECT_OPCODE_NAMES[self]
    end

    # Looks up an instruction by its text format name.
    def self.from_name(name : String) : AtomicObjectOpcode?
      ATOMIC_OBJECT_OPCODE_NAMES_INDEX[name]?
    end
  end

  private ATOMIC_OBJECT_OPERATIONS = {
    "get"     => AtomicOperation::Load,
    "get_s"   => AtomicOperation::Load,
    "get_u"   => AtomicOperation::Load,
    "set"     => AtomicOperation::Store,
    "add"     => AtomicOperation::Add,
    "sub"     => AtomicOperation::Sub,
    "and"     => AtomicOperation::And,
    "or"      => AtomicOperation::Or,
    "xor"     => AtomicOperation::Xor,
    "xchg"    => AtomicOperation::Xchg,
    "cmpxchg" => AtomicOperation::Cmpxchg,
  }

  private ATOMIC_OBJECT_OPCODE_NAMES = AtomicObjectOpcode.values.to_h do |opcode|
    # `StructAtomicGetS` is `struct.atomic.get_s`.
    {opcode, opcode.to_s.underscore.gsub('_', '.').sub(/\.([su])$/, "_\\1")}
  end

  private ATOMIC_OBJECT_OPCODE_NAMES_INDEX = ATOMIC_OBJECT_OPCODE_NAMES.invert
end
