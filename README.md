# awsm-ast

[![CI](https://github.com/awsm-cr/awsm-ast/actions/workflows/ci.yml/badge.svg)](https://github.com/awsm-cr/awsm-ast/actions/workflows/ci.yml)

Zero-dependency foundation shard for the [`awsm-cr`](https://github.com/awsm-cr) WebAssembly ecosystem. `awsm-ast` defines the shared core WebAssembly 3.0 type system, Abstract Syntax Tree (AST), runtime value representations (`Value`, `V128`), error hierarchy, and LEB128 integer encoding/decoding primitives used by every parser, validator, compiler, and runtime shard.

## Why Use `awsm-ast`?

Use `awsm-ast` directly when building WebAssembly tooling in Crystal — such as static analyzers, code generators, binary/text transformers, or custom execution backends — without pulling in parsers, validators, or a runtime.

## Features & Capabilities

- **WebAssembly 3.0 Type System (`Awsm::Types`)**:
  - Core value types (`i32`, `i64`, `f32`, `f64`, `v128`, `funcref`, `externref`)
  - Wasm 3.0 typed references & GC types (`SubType`, `StructType`, `ArrayType`, `FieldType`, `HeapType`, `RefType`, `TagType`, recursive type groups in a `TypeSection`)
  - `TypeRegistry`, which gives equal types of any number of modules the same identity, and `ResolvedTypes`, which decides subtyping and import matching
  - `FuncType`, `TableType`, `MemType` (32-bit and `Memory64`, optionally shared between threads), `GlobalType`, `Limits`, `ExternalKind`
- **Complete Instruction & Module AST (`Awsm::AST`)**:
  - Full core MVP + Wasm 2.0 instruction set (control flow, parametric, variable, table, memory, bulk memory, numeric, saturating truncation, sign-extension)
  - 128-bit SIMD (`0xFD`) and Relaxed SIMD (`0x100..0x113`) instructions (`SimdInstruction`, `SimdOpcode`)
  - Atomic (`0xFE`) instructions of the threads proposal (`AtomicMemInstruction`, `AtomicFenceInstruction`, `AtomicOpcode`)
  - Shared types, thread-local globals, wait queues and the instructions (`AtomicObjectInstruction`, `WaitQueueInstruction`, `PublishInstruction`) of the unfinished [shared-everything-threads](https://github.com/WebAssembly/shared-everything-threads) proposal. `ProvisionalEncoding` has the encodings that nobody but awsm uses
  - Wasm 3.0 proposals: Tail Calls (`return_call`, `return_call_indirect`, `return_call_ref`), Exception Handling (`tag`, `throw`, `throw_ref`, `try_table`), Typed Function References (`call_ref`), Multi-Memory, Memory64, and WasmGC (`0xFB` struct/array/i31/cast instructions)
  - Full `AST::Module` model (types, imports, functions, tables, memories, globals, tags, exports, start, elements, data, custom sections) with JSON serialization
- **Unboxed Runtime Value & SIMD Primitives**:
  - `Awsm::Value` (a number, vector or reference)
  - `Awsm::Runtime::V128` (128-bit vector value with lane accessors for `i8x16`, `i16x8`, `i32x4`, `i64x2`, `f32x4`, `f64x2`)
- **Typed Error Hierarchy (`Awsm::Error`)**:
  - `InvalidMagic`, `InvalidVersion`, `UnknownSection`, `UnexpectedEnd`, `ParseError`, `ValidationError`, `Unreachable`, `DivisionByZero`, `IntegerOverflow`, `MemoryAccessOutOfBounds`, `CallStackLimitExceeded`, `TypeMismatch`, and more
- **Limits on work (`Awsm::WorkLimit`)**:
  - Bounds how much decoding, validating, optimizing and compiling may do in a block, lets other fibers run meanwhile, and stops it on request from any fiber or thread
- **LEB128 Primitives (`Awsm::LEB128`)**:
  - Unsigned and signed 32-bit/64-bit LEB128 encoding and decoding with overflow protection

## Installation

Add `awsm-ast` to your `shard.yml`:

```yaml
dependencies:
  awsm-ast:
    github: awsm-cr/awsm-ast
    version: ~> 0.1.0
```

Run `shards install`.

## Usage

### Constructing a WebAssembly Module AST

```crystal
require "awsm-ast"

mod = Awsm::AST::Module.new

# Define function signature: (param i32 i32) (result i32)
func_type = Awsm::Types::FuncType.new(
  [Awsm::Types::ValueType::I32, Awsm::Types::ValueType::I32],
  [Awsm::Types::ValueType::I32]
)
mod.types << func_type

# Define linear memory: min 1 page (64 KiB), max 4 pages
mod.memories << Awsm::Types::MemType.new(Awsm::Types::Limits.new(1_u32, 4_u32))

# Build function body: local.get 0; local.get 1; i32.add
body = [
  Awsm::AST::VarInstruction.new(Awsm::AST::Opcode::LocalGet, 0_u32),
  Awsm::AST::VarInstruction.new(Awsm::AST::Opcode::LocalGet, 1_u32),
  Awsm::AST::SimpleInstruction.new(Awsm::AST::Opcode::I32Add),
] of Awsm::AST::Instruction

mod.functions << Awsm::AST::Function.new(0_u32, [] of Awsm::Types::ValueType, body)
mod.exports << Awsm::AST::Export.new("add", Awsm::Types::ExternalKind::Function, 0_u32)
```

### Working with `Value`, `V128`, and `LEB128`

```crystal
require "awsm-ast"

v = Awsm::Value.i32(42)
puts v.as_i32 # => 42

vec = Awsm::Runtime::V128.zero.with_u32(1, 7_u32)
puts vec.i32(1) # => 7

io = IO::Memory.new
Awsm::LEB128.write_u32(io, 624_485_u32)
io.rewind
puts Awsm::LEB128.read_u32(io) # => 624485
```

## Development & Testing

```bash
crystal spec
crystal tool format --check
```

## License

MIT — see [LICENSE](LICENSE).
