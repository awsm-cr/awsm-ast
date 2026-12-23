# awsm-ast

[![CI](https://github.com/awsm-cr/awsm-ast/actions/workflows/ci.yml/badge.svg)](https://github.com/awsm-cr/awsm-ast/actions/workflows/ci.yml)

Zero-dependency core WebAssembly 3.0 types, errors, `Value`/`V128`, AST (`Module`, `Instruction`, SIMD `0xFD`, v3/WasmGC/EH `0xFB`), and LEB128 primitives for Crystal.

Part of the [`awsm-cr`](https://github.com/awsm-cr) composable WebAssembly ecosystem.

## Installation

```yaml
dependencies:
  awsm-ast:
    github: awsm-cr/awsm-ast
```

## Usage

```crystal
require "awsm-ast"

mod = Awsm::AST::Module.new
func_type = Awsm::Types::FuncType.new(
  [Awsm::Types::ValueType::I32, Awsm::Types::ValueType::I32],
  [Awsm::Types::ValueType::I32]
)
mod.types << func_type
mod.function_types << 0_u32
mod.exports << Awsm::AST::Export.new("add", Awsm::Types::ExternalKind::Function, 0_u32)
```

## License

MIT — see [LICENSE](LICENSE).
