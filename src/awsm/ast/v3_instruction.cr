# WebAssembly 3.0 AST instruction definitions.
#
# Reopens `Awsm::AST` to define instruction nodes for Tail Calls, Typed
# Function References, Exception Handling (`try_table`, `throw`), and WasmGC
# (`0xFB`-prefixed struct, array, i31, and cast instructions).
#
# ```
# tail_call = Awsm::AST::ReturnCallInstruction.new(0_u32)
# tail_call.func_idx # => 0_u32
# ```
module Awsm::AST
  # --- Tail Calls (Wasm 3.0) ---

  # Direct tail-call instruction (`return_call`, opcode `0x12`).
  #
  # Calls a function by index in tail position, replacing the current call frame.
  #
  # ```
  # inst = Awsm::AST::ReturnCallInstruction.new(0_u32)
  # inst.func_idx # => 0_u32
  # ```
  class ReturnCallInstruction < Instruction
    # Index of the target function to tail-call
    getter func_idx : UInt32

    # Creates a new `return_call` instruction.
    #
    # - *func_idx* : Index of the function to tail-call
    def initialize(@func_idx : UInt32)
      super(Opcode::ReturnCall)
    end
  end

  # Indirect tail-call instruction (`return_call_indirect`, opcode `0x13`).
  #
  # Calls a function through a table in tail position, checking its signature
  # against *type_idx*.
  #
  # ```
  # inst = Awsm::AST::ReturnCallIndirectInstruction.new(type_idx: 0_u32, table_idx: 0_u32)
  # ```
  class ReturnCallIndirectInstruction < Instruction
    # Type index specifying the expected function signature
    getter type_idx : UInt32
    # Table index from which to look up the function reference
    getter table_idx : UInt32

    # Creates a new `return_call_indirect` instruction.
    #
    # - *type_idx* : Index of the expected function signature in the type section
    # - *table_idx* : Index of the table (defaults to `0_u32`)
    def initialize(@type_idx : UInt32, @table_idx : UInt32 = 0_u32)
      super(Opcode::ReturnCallIndirect)
    end
  end

  # --- Typed Function References (Wasm 3.0) ---

  # Typed function-reference call instruction (`call_ref`, opcode `0x14`).
  #
  # Calls a typed function reference popped from the stack.
  #
  # ```
  # inst = Awsm::AST::CallRefInstruction.new(type_idx: 0_u32)
  # inst.type_idx # => 0_u32
  # ```
  class CallRefInstruction < Instruction
    # Type index of the function reference signature
    getter type_idx : UInt32

    # Creates a new `call_ref` instruction.
    #
    # - *type_idx* : Type index of the called function reference
    def initialize(@type_idx : UInt32)
      super(Opcode::CallRef)
    end
  end

  # Typed function-reference tail-call instruction (`return_call_ref`, opcode `0x15`).
  #
  # Calls a typed function reference popped from the stack in tail position.
  #
  # ```
  # inst = Awsm::AST::ReturnCallRefInstruction.new(type_idx: 0_u32)
  # inst.type_idx # => 0_u32
  # ```
  class ReturnCallRefInstruction < Instruction
    # Type index of the function reference signature
    getter type_idx : UInt32

    # Creates a new `return_call_ref` instruction.
    #
    # - *type_idx* : Type index of the tail-called function reference
    def initialize(@type_idx : UInt32)
      super(Opcode::ReturnCallRef)
    end
  end

  # Conditional branch on nullability (`br_on_null` `0xD5` / `br_on_non_null` `0xD6`).
  #
  # Branches to *label_idx* if the reference on the stack is null (or non-null).
  #
  # ```
  # inst = Awsm::AST::BrOnNullInstruction.new(Awsm::AST::Opcode::BrOnNull, 0_u32)
  # inst.label_idx # => 0_u32
  # ```
  class BrOnNullInstruction < Instruction
    # Relative label index to branch to
    getter label_idx : UInt32

    # Creates a new `br_on_null` or `br_on_non_null` instruction.
    #
    # - *opcode* : Either `Opcode::BrOnNull` or `Opcode::BrOnNonNull`
    # - *label_idx* : Relative target label index
    def initialize(opcode : Opcode, @label_idx : UInt32)
      super(opcode)
    end
  end

  # --- Exception Handling (Wasm 3.0) ---

  # Exception throw instruction (`throw`, opcode `0x08`).
  #
  # Pops tag payload values from the stack and throws an exception with *tag_idx*.
  #
  # ```
  # inst = Awsm::AST::ThrowInstruction.new(tag_idx: 0_u32)
  # inst.tag_idx # => 0_u32
  # ```
  class ThrowInstruction < Instruction
    # Index of the exception tag to throw
    getter tag_idx : UInt32

    # Creates a new `throw` instruction.
    #
    # - *tag_idx* : Index of the exception tag in the tag index space
    def initialize(@tag_idx : UInt32)
      super(Opcode::Throw)
    end
  end

  # Catch clause for a `try_table` instruction (opcode `0x1F`).
  #
  # Describes how exceptions thrown within a `try_table` body are matched and
  # redirected to an enclosing label.
  #
  # ```
  # clause = Awsm::AST::CatchClause.new(
  #   Awsm::AST::CatchClause::Kind::Catch,
  #   label_idx: 0_u32,
  #   tag_idx: 0_u32
  # )
  # ```
  struct CatchClause
    # Kind of catch handler in a `try_table` clause.
    #
    # ```
    # kind = Awsm::AST::CatchClause::Kind::CatchAll
    # kind.catch_all? # => true
    # ```
    enum Kind : UInt8
      Catch       = 0x00 # catch tag_idx label_idx
      CatchRef    = 0x01 # catch_ref tag_idx label_idx
      CatchAll    = 0x02 # catch_all label_idx
      CatchAllRef = 0x03 # catch_all_ref label_idx
    end

    # Kind of catch clause
    getter kind : Kind
    # Optional tag index (present for `Catch` and `CatchRef`, `nil` for catch-all)
    getter tag_idx : UInt32?
    # Relative label index to branch to when an exception matches
    getter label_idx : UInt32

    # Creates a new catch clause.
    #
    # - *kind* : Catch clause kind
    # - *label_idx* : Relative label index to branch to on match
    # - *tag_idx* : Exception tag index (required for `Kind::Catch` and `Kind::CatchRef`)
    def initialize(@kind : Kind, @label_idx : UInt32, @tag_idx : UInt32? = nil)
    end
  end

  # Structured exception-handling block (`try_table`, opcode `0x1F`).
  #
  # Executes *body* with the exception handlers specified in *catches* active.
  #
  # ```
  # clause = Awsm::AST::CatchClause.new(Awsm::AST::CatchClause::Kind::CatchAll, 0_u32)
  # inst = Awsm::AST::TryTableInstruction.new(
  #   Awsm::AST::BlockType.empty,
  #   [clause],
  #   [Awsm::AST::SimpleInstruction.new(Awsm::AST::Opcode::Nop)] of Awsm::AST::Instruction
  # )
  # ```
  class TryTableInstruction < Instruction
    # Block signature of the `try_table`
    getter block_type : BlockType
    # Catch clauses evaluated in order when an exception is thrown
    getter catches : Array(CatchClause)
    # Body instructions executed inside the `try_table`
    getter body : Expression

    # Creates a new `try_table` instruction.
    #
    # - *block_type* : Block type signature
    # - *catches* : Ordered list of catch clauses
    # - *body* : Instructions executed within the protected block
    def initialize(@block_type : BlockType, @catches : Array(CatchClause), @body : Expression)
      super(Opcode::TryTable)
    end
  end

  # --- WasmGC (0xFB prefix, Wasm 3.0) ---

  # 0xFB-prefixed WasmGC opcodes (Wasm 3.0).
  #
  # Covers garbage-collected struct and array allocation/access, `i31` unboxed
  # scalar references, runtime reference type tests/casts, and host conversions.
  #
  # ```
  # op = Awsm::AST::GcOpcode.from_name("struct.new")
  # op.try(&.to_name) # => "struct.new"
  # ```
  enum GcOpcode : UInt32
    StructNew        = 0x00
    StructNewDefault = 0x01
    StructGet        = 0x02
    StructGetS       = 0x03
    StructGetU       = 0x04
    StructSet        = 0x05
    ArrayNew         = 0x06
    ArrayNewDefault  = 0x07
    ArrayNewFixed    = 0x08
    ArrayNewData     = 0x09
    ArrayNewElem     = 0x0A
    ArrayGet         = 0x0B
    ArrayGetS        = 0x0C
    ArrayGetU        = 0x0D
    ArraySet         = 0x0E
    ArrayLen         = 0x0F
    ArrayFill        = 0x10
    ArrayCopy        = 0x11
    ArrayInitData    = 0x12
    ArrayInitElem    = 0x13
    RefTest          = 0x14
    RefTestNull      = 0x15
    RefCast          = 0x16
    RefCastNull      = 0x17
    BrOnCast         = 0x18
    BrOnCastFail     = 0x19
    AnyConvertExtern = 0x1A
    ExternConvertAny = 0x1B
    RefI31           = 0x1C
    I31GetS          = 0x1D
    I31GetU          = 0x1E

    # Parses a WAT text format name into a `GcOpcode`.
    #
    # Returns the matching `GcOpcode`, or `nil` if *name* is not recognized.
    #
    # - *name* : WAT instruction mnemonic (e.g., `"struct.new"`)
    #
    # ```
    # Awsm::AST::GcOpcode.from_name("array.len") # => Awsm::AST::GcOpcode::ArrayLen
    # Awsm::AST::GcOpcode.from_name("unknown")   # => nil
    # ```
    def self.from_name(name : String) : GcOpcode?
      GC_NAME_TO_OPCODE[name]?
    end

    # Converts this GC opcode to its WebAssembly Text (WAT) format name.
    #
    # Returns the WAT mnemonic string, or `"gc_0x<hex>"` if unmapped.
    #
    # ```
    # Awsm::AST::GcOpcode::StructNew.to_name # => "struct.new"
    # ```
    def to_name : String
      GC_OPCODE_TO_NAME[self]? || "gc_0x#{value.to_s(16)}"
    end
  end

  GC_NAME_TO_OPCODE = {
    "struct.new"         => GcOpcode::StructNew,
    "struct.new_default" => GcOpcode::StructNewDefault,
    "struct.get"         => GcOpcode::StructGet,
    "struct.get_s"       => GcOpcode::StructGetS,
    "struct.get_u"       => GcOpcode::StructGetU,
    "struct.set"         => GcOpcode::StructSet,
    "array.new"          => GcOpcode::ArrayNew,
    "array.new_default"  => GcOpcode::ArrayNewDefault,
    "array.new_fixed"    => GcOpcode::ArrayNewFixed,
    "array.new_data"     => GcOpcode::ArrayNewData,
    "array.new_elem"     => GcOpcode::ArrayNewElem,
    "array.get"          => GcOpcode::ArrayGet,
    "array.get_s"        => GcOpcode::ArrayGetS,
    "array.get_u"        => GcOpcode::ArrayGetU,
    "array.set"          => GcOpcode::ArraySet,
    "array.len"          => GcOpcode::ArrayLen,
    "array.fill"         => GcOpcode::ArrayFill,
    "array.copy"         => GcOpcode::ArrayCopy,
    "array.init_data"    => GcOpcode::ArrayInitData,
    "array.init_elem"    => GcOpcode::ArrayInitElem,
    "ref.test"           => GcOpcode::RefTest,
    "ref.cast"           => GcOpcode::RefCast,
    "br_on_cast"         => GcOpcode::BrOnCast,
    "br_on_cast_fail"    => GcOpcode::BrOnCastFail,
    "any.convert_extern" => GcOpcode::AnyConvertExtern,
    "extern.convert_any" => GcOpcode::ExternConvertAny,
    "ref.i31"            => GcOpcode::RefI31,
    "i31.get_s"          => GcOpcode::I31GetS,
    "i31.get_u"          => GcOpcode::I31GetU,
  }

  GC_OPCODE_TO_NAME = GC_NAME_TO_OPCODE.invert

  # Simple WasmGC instruction with no immediate operands.
  #
  # Covers `array.len`, `ref.i31`, `i31.get_s`, `i31.get_u`,
  # `any.convert_extern`, and `extern.convert_any`.
  #
  # ```
  # inst = Awsm::AST::GcSimpleInstruction.new(Awsm::AST::GcOpcode::ArrayLen)
  # inst.gc_opcode # => Awsm::AST::GcOpcode::ArrayLen
  # ```
  class GcSimpleInstruction < Instruction
    # The WasmGC opcode
    getter gc_opcode : GcOpcode

    # Creates a new simple WasmGC instruction.
    #
    # - *gc_opcode* : The `GcOpcode` for this instruction
    def initialize(@gc_opcode : GcOpcode)
      super(Opcode::Nop)
    end
  end

  # WasmGC instruction with a single type index immediate.
  #
  # Covers `struct.new`, `struct.new_default`, `array.new`, `array.new_default`,
  # `array.get`, `array.get_s`, `array.get_u`, `array.set`, and `array.fill`.
  #
  # ```
  # inst = Awsm::AST::GcTypeInstruction.new(Awsm::AST::GcOpcode::StructNew, 0_u32)
  # inst.type_idx # => 0_u32
  # ```
  class GcTypeInstruction < Instruction
    # The WasmGC opcode
    getter gc_opcode : GcOpcode
    # Target struct or array type index
    getter type_idx : UInt32

    # Creates a new type-indexed WasmGC instruction.
    #
    # - *gc_opcode* : The `GcOpcode` for this instruction
    # - *type_idx* : Index of the struct or array type in the type section
    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # WasmGC struct field access instruction.
  #
  # Covers `struct.get`, `struct.get_s`, `struct.get_u`, and `struct.set`.
  #
  # ```
  # inst = Awsm::AST::GcStructFieldInstruction.new(
  #   Awsm::AST::GcOpcode::StructGet,
  #   type_idx: 0_u32,
  #   field_idx: 1_u32
  # )
  # ```
  class GcStructFieldInstruction < Instruction
    # The struct field opcode
    getter gc_opcode : GcOpcode
    # Index of the struct type
    getter type_idx : UInt32
    # Index of the field within the struct type
    getter field_idx : UInt32

    # Creates a new struct field access instruction.
    #
    # - *gc_opcode* : One of `StructGet`, `StructGetS`, `StructGetU`, or `StructSet`
    # - *type_idx* : Index of the struct type
    # - *field_idx* : Zero-based field index within the struct
    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32, @field_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # WasmGC fixed-length array creation instruction (`array.new_fixed`).
  #
  # Allocates a new array of *type_idx* initialized from *count* values on the stack.
  #
  # ```
  # inst = Awsm::AST::GcArrayNewFixedInstruction.new(type_idx: 0_u32, count: 4_u32)
  # inst.count # => 4_u32
  # ```
  class GcArrayNewFixedInstruction < Instruction
    # Index of the array type
    getter type_idx : UInt32
    # Number of initial elements popped from the stack
    getter count : UInt32

    # Creates a new `array.new_fixed` instruction.
    #
    # - *type_idx* : Index of the array type
    # - *count* : Number of elements to pop and store in the new array
    def initialize(@type_idx : UInt32, @count : UInt32)
      super(Opcode::Nop)
    end
  end

  # WasmGC array segment initialization instruction.
  #
  # Covers `array.new_data`, `array.new_elem`, `array.init_data`, and
  # `array.init_elem`, which initialize arrays from passive data or element segments.
  #
  # ```
  # inst = Awsm::AST::GcArraySegInstruction.new(
  #   Awsm::AST::GcOpcode::ArrayNewData,
  #   type_idx: 0_u32,
  #   seg_idx: 0_u32
  # )
  # ```
  class GcArraySegInstruction < Instruction
    # The array segment opcode
    getter gc_opcode : GcOpcode
    # Index of the array type
    getter type_idx : UInt32
    # Index of the data or element segment
    getter seg_idx : UInt32

    # Creates a new array segment instruction.
    #
    # - *gc_opcode* : One of `ArrayNewData`, `ArrayNewElem`, `ArrayInitData`, or `ArrayInitElem`
    # - *type_idx* : Index of the array type
    # - *seg_idx* : Index of the data or element segment
    def initialize(@gc_opcode : GcOpcode, @type_idx : UInt32, @seg_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # WasmGC array copy instruction (`array.copy`).
  #
  # Copies a range of elements from an array of *src_type_idx* into an array of
  # *dst_type_idx*.
  #
  # ```
  # inst = Awsm::AST::GcArrayCopyInstruction.new(dst_type_idx: 0_u32, src_type_idx: 0_u32)
  # ```
  class GcArrayCopyInstruction < Instruction
    # Destination array type index
    getter dst_type_idx : UInt32
    # Source array type index
    getter src_type_idx : UInt32

    # Creates a new `array.copy` instruction.
    #
    # - *dst_type_idx* : Type index of the destination array
    # - *src_type_idx* : Type index of the source array
    def initialize(@dst_type_idx : UInt32, @src_type_idx : UInt32)
      super(Opcode::Nop)
    end
  end

  # WasmGC reference type test or cast instruction.
  #
  # Covers `ref.test`, `ref.test null`, `ref.cast`, and `ref.cast null`.
  #
  # ```
  # heap_type = Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::Struct)
  # inst = Awsm::AST::GcRefCastInstruction.new(Awsm::AST::GcOpcode::RefCastNull, heap_type)
  # inst.nullable? # => true
  # ```
  class GcRefCastInstruction < Instruction
    # The reference test or cast opcode
    getter gc_opcode : GcOpcode
    # Target heap type being tested or cast to
    getter heap_type : Types::HeapType

    # Creates a new reference test or cast instruction.
    #
    # - *gc_opcode* : One of `RefTest`, `RefTestNull`, `RefCast`, or `RefCastNull`
    # - *heap_type* : Target heap type
    def initialize(@gc_opcode : GcOpcode, @heap_type : Types::HeapType)
      super(Opcode::Nop)
    end

    # Returns `true` if null references succeed for this test or cast.
    def nullable? : Bool
      @gc_opcode.ref_test_null? || @gc_opcode.ref_cast_null?
    end
  end

  # WasmGC conditional branch on cast (`br_on_cast` / `br_on_cast_fail`).
  #
  # Tests whether a reference of *source_type* can be cast to *target_type* and
  # branches to *label_idx* on success (`BrOnCast`) or failure (`BrOnCastFail`).
  #
  # ```
  # any_ht = Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::Any)
  # i31_ht = Awsm::Types::HeapType.abstract(Awsm::Types::AbstractHeapType::I31)
  # inst = Awsm::AST::GcBrOnCastInstruction.new(
  #   Awsm::AST::GcOpcode::BrOnCast,
  #   flags: 0x01_u8,
  #   label_idx: 0_u32,
  #   source_type: any_ht,
  #   target_type: i31_ht
  # )
  # inst.source_nullable? # => true
  # ```
  class GcBrOnCastInstruction < Instruction
    # Either `GcOpcode::BrOnCast` or `GcOpcode::BrOnCastFail`
    getter gc_opcode : GcOpcode
    # Nullability bitmask (bit 0 = source nullable, bit 1 = target nullable)
    getter flags : UInt8
    # Relative target label index
    getter label_idx : UInt32
    # Source reference heap type
    getter source_type : Types::HeapType
    # Target reference heap type
    getter target_type : Types::HeapType

    # Creates a new `br_on_cast` or `br_on_cast_fail` instruction.
    #
    # - *gc_opcode* : `GcOpcode::BrOnCast` or `GcOpcode::BrOnCastFail`
    # - *flags* : Nullability flags (bit 0 = source nullable, bit 1 = target nullable)
    # - *label_idx* : Relative label index to branch to
    # - *source_type* : Heap type of the input reference
    # - *target_type* : Target heap type for the cast
    def initialize(@gc_opcode : GcOpcode, @flags : UInt8, @label_idx : UInt32,
                   @source_type : Types::HeapType, @target_type : Types::HeapType)
      super(Opcode::Nop)
    end

    # Returns `true` if the source reference type permits null values (flag bit 0).
    def source_nullable? : Bool
      (@flags & 0x01_u8) != 0
    end

    # Returns `true` if the target reference type permits null values (flag bit 1).
    def target_nullable? : Bool
      (@flags & 0x02_u8) != 0
    end
  end
end
