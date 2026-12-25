require "./awsm/errors"
require "./awsm/types/value_type"
require "./awsm/types/composite_type"
require "./awsm/types/extern_type"
require "./awsm/types/type_section"
require "./awsm/types/canonical_type"
require "./awsm/types/resolved_types"
require "./awsm/types/type_registry"
require "./awsm/leb128"
require "./awsm/ast/opcode"
require "./awsm/ast/gc_opcode"
require "./awsm/ast/simd_opcode"
require "./awsm/ast/instruction"
require "./awsm/ast/bulk_instruction"
require "./awsm/ast/gc_instruction"
require "./awsm/ast/simd_instruction"
require "./awsm/ast/module"
require "./awsm/ast/index_spaces"
require "./awsm/runtime/v128"
require "./awsm/runtime/value"

# WebAssembly in pure Crystal, made of the shards at https://github.com/awsm-cr.
module Awsm
end
