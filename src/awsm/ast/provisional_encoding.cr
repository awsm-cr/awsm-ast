module Awsm::AST
  # Encodings that awsm had to choose, for parts of the shared-everything-threads
  # proposal that have none in the proposal, nor in V8, Binaryen or any other tool as
  # of December 2026. **They will change** as soon as someone decides on others. None
  # of them means anything else in those tools.
  #
  # Everything else of the proposal is encoded like in V8 and Binaryen. That is also
  # what the proposal says, except for the heap type `waitqueue`: it says `0x68`,
  # which belongs to continuations.
  module ProvisionalEncoding
    # `global.wait`, after the prefix `0xFE`. An index of a global follows.
    GLOBAL_WAIT = 0x09_u32
    # `table.wait`, after the prefix `0xFE`. An index of a table follows.
    TABLE_WAIT = 0x0A_u32
    # `memory.wait32`, after the prefix `0xFE`. An index of a memory follows.
    MEMORY_WAIT32 = 0x0B_u32
    # `memory.wait64`, after the prefix `0xFE`. An index of a memory follows.
    MEMORY_WAIT64 = 0x0C_u32
    # Set in the mutability of a global of which every thread has its own. `0x04` is what
    # the tests of the standard use for a byte that means nothing.
    THREAD_LOCAL = 0x08_u8
  end
end
