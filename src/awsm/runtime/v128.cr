# Runtime value representations for WebAssembly execution, including stack
# values and 128-bit SIMD vectors.
#
# ```
# vec = Awsm::Runtime::V128.splat_i32(42)
# vec.i32(0) # => 42
# ```
module Awsm::Runtime
  # 128-bit SIMD vector value (WebAssembly `v128`).
  #
  # Stored as two little-endian `UInt64` words (`lo` for bytes 0..7 and `hi`
  # for bytes 8..15), occupying 16 bytes on the stack. Provides typed lane
  # accessors, functional lane updaters, lane-generator builders, splat
  # constructors, and 128-bit bitwise operations.
  #
  # ```
  # v = Awsm::Runtime::V128.build_i32 { |i| i + 1 }
  # v.i32(0) # => 1
  # v.i32(3) # => 4
  # ```
  struct V128
    getter lo : UInt64
    getter hi : UInt64

    # Creates a new `V128` from its lower and upper 64-bit little-endian words.
    #
    # - *lo*: Lower 64 bits (bytes 0..7, defaults to `0_u64`).
    # - *hi*: Upper 64 bits (bytes 8..15, defaults to `0_u64`).
    def initialize(@lo : UInt64 = 0_u64, @hi : UInt64 = 0_u64)
    end

    # Returns a zero-initialized `V128` (all 128 bits cleared).
    #
    # - Returns: `V128.new(0_u64, 0_u64)`.
    #
    # ```
    # Awsm::Runtime::V128.zero.any_true? # => false
    # ```
    def self.zero : V128
      new(0_u64, 0_u64)
    end

    # Constructs a `V128` from 16 little-endian bytes.
    #
    # - *bytes*: An `Indexable(UInt8)` containing at least 16 bytes.
    # - Returns: The decoded `V128` value.
    #
    # ```
    # bytes = StaticArray(UInt8, 16).new { |i| i.to_u8 }
    # v = Awsm::Runtime::V128.from_bytes(bytes)
    # v.u8(15) # => 15_u8
    # ```
    def self.from_bytes(bytes : Indexable(UInt8)) : V128
      lo = 0_u64
      hi = 0_u64
      8.times { |i| lo |= bytes[i].to_u64 << (i * 8) }
      8.times { |i| hi |= bytes[i + 8].to_u64 << (i * 8) }
      new(lo, hi)
    end

    # Serializes this `V128` into a 16-byte little-endian `StaticArray`.
    #
    # - Returns: `StaticArray(UInt8, 16)` containing bytes 0..15 in little-endian order.
    def to_bytes : StaticArray(UInt8, 16)
      out = StaticArray(UInt8, 16).new(0_u8)
      8.times { |i| out[i] = ((@lo >> (i * 8)) & 0xFF_u64).to_u8 }
      8.times { |i| out[i + 8] = ((@hi >> (i * 8)) & 0xFF_u64).to_u8 }
      out
    end

    # --- Lane getters / setters ---

    # Extracts the unsigned 8-bit integer at *lane* (`0..15`).
    #
    # - *lane*: Zero-based byte lane index (`0..15`).
    # - Returns: The `UInt8` value in that lane.
    def u8(lane : Int) : UInt8
      if lane < 8
        ((@lo >> (lane * 8)) & 0xFF_u64).to_u8
      else
        ((@hi >> ((lane - 8) * 8)) & 0xFF_u64).to_u8
      end
    end

    # Extracts the signed 8-bit integer at *lane* (`0..15`).
    #
    # - *lane*: Zero-based byte lane index (`0..15`).
    # - Returns: The `Int8` value in that lane.
    def i8(lane : Int) : Int8
      u8(lane).unsafe_as(Int8)
    end

    # Extracts the unsigned 16-bit integer at *lane* (`0..7`).
    #
    # - *lane*: Zero-based 16-bit lane index (`0..7`).
    # - Returns: The `UInt16` value in that lane.
    def u16(lane : Int) : UInt16
      if lane < 4
        ((@lo >> (lane * 16)) & 0xFFFF_u64).to_u16
      else
        ((@hi >> ((lane - 4) * 16)) & 0xFFFF_u64).to_u16
      end
    end

    # Extracts the signed 16-bit integer at *lane* (`0..7`).
    #
    # - *lane*: Zero-based 16-bit lane index (`0..7`).
    # - Returns: The `Int16` value in that lane.
    def i16(lane : Int) : Int16
      u16(lane).unsafe_as(Int16)
    end

    # Extracts the unsigned 32-bit integer at *lane* (`0..3`).
    #
    # - *lane*: Zero-based 32-bit lane index (`0..3`).
    # - Returns: The `UInt32` value in that lane.
    def u32(lane : Int) : UInt32
      case lane
      when 0 then (@lo & 0xFFFF_FFFF_u64).to_u32
      when 1 then (@lo >> 32).to_u32
      when 2 then (@hi & 0xFFFF_FFFF_u64).to_u32
      else        (@hi >> 32).to_u32
      end
    end

    # Extracts the signed 32-bit integer at *lane* (`0..3`).
    #
    # - *lane*: Zero-based 32-bit lane index (`0..3`).
    # - Returns: The `Int32` value in that lane.
    def i32(lane : Int) : Int32
      u32(lane).unsafe_as(Int32)
    end

    # Extracts the unsigned 64-bit integer at *lane* (`0..1`).
    #
    # - *lane*: Zero-based 64-bit lane index (`0` for `lo`, `1` for `hi`).
    # - Returns: The `UInt64` value in that lane.
    def u64(lane : Int) : UInt64
      lane == 0 ? @lo : @hi
    end

    # Extracts the signed 64-bit integer at *lane* (`0..1`).
    #
    # - *lane*: Zero-based 64-bit lane index (`0..1`).
    # - Returns: The `Int64` value in that lane.
    def i64(lane : Int) : Int64
      u64(lane).unsafe_as(Int64)
    end

    # Extracts the 32-bit IEEE 754 float at *lane* (`0..3`).
    #
    # - *lane*: Zero-based 32-bit lane index (`0..3`).
    # - Returns: The `Float32` value in that lane.
    def f32(lane : Int) : Float32
      u32(lane).unsafe_as(Float32)
    end

    # Extracts the 64-bit IEEE 754 float at *lane* (`0..1`).
    #
    # - *lane*: Zero-based 64-bit lane index (`0..1`).
    # - Returns: The `Float64` value in that lane.
    def f64(lane : Int) : Float64
      u64(lane).unsafe_as(Float64)
    end

    # Returns a copy of this vector with 8-bit *lane* (`0..15`) replaced by *val*.
    #
    # - *lane*: Zero-based byte lane index (`0..15`).
    # - *val*: New `UInt8` lane value.
    # - Returns: A new `V128` with the updated lane.
    def with_u8(lane : Int, val : UInt8) : V128
      if lane < 8
        shift = lane * 8
        mask = ~(0xFF_u64 << shift)
        V128.new((@lo & mask) | (val.to_u64 << shift), @hi)
      else
        shift = (lane - 8) * 8
        mask = ~(0xFF_u64 << shift)
        V128.new(@lo, (@hi & mask) | (val.to_u64 << shift))
      end
    end

    # Returns a copy of this vector with 16-bit *lane* (`0..7`) replaced by *val*.
    #
    # - *lane*: Zero-based 16-bit lane index (`0..7`).
    # - *val*: New `UInt16` lane value.
    # - Returns: A new `V128` with the updated lane.
    def with_u16(lane : Int, val : UInt16) : V128
      if lane < 4
        shift = lane * 16
        mask = ~(0xFFFF_u64 << shift)
        V128.new((@lo & mask) | (val.to_u64 << shift), @hi)
      else
        shift = (lane - 4) * 16
        mask = ~(0xFFFF_u64 << shift)
        V128.new(@lo, (@hi & mask) | (val.to_u64 << shift))
      end
    end

    # Returns a copy of this vector with 32-bit *lane* (`0..3`) replaced by *val*.
    #
    # - *lane*: Zero-based 32-bit lane index (`0..3`).
    # - *val*: New `UInt32` lane value.
    # - Returns: A new `V128` with the updated lane.
    def with_u32(lane : Int, val : UInt32) : V128
      case lane
      when 0 then V128.new((@lo & 0xFFFF_FFFF_0000_0000_u64) | val.to_u64, @hi)
      when 1 then V128.new((@lo & 0x0000_0000_FFFF_FFFF_u64) | (val.to_u64 << 32), @hi)
      when 2 then V128.new(@lo, (@hi & 0xFFFF_FFFF_0000_0000_u64) | val.to_u64)
      else        V128.new(@lo, (@hi & 0x0000_0000_FFFF_FFFF_u64) | (val.to_u64 << 32))
      end
    end

    # Returns a copy of this vector with 64-bit *lane* (`0..1`) replaced by *val*.
    #
    # - *lane*: Zero-based 64-bit lane index (`0` for `lo`, `1` for `hi`).
    # - *val*: New `UInt64` lane value.
    # - Returns: A new `V128` with the updated lane.
    def with_u64(lane : Int, val : UInt64) : V128
      lane == 0 ? V128.new(val, @hi) : V128.new(@lo, val)
    end

    # Returns a copy of this vector with 32-bit float *lane* (`0..3`) replaced
    # by *val*.
    #
    # - *lane*: Zero-based 32-bit lane index (`0..3`).
    # - *val*: New `Float32` lane value.
    # - Returns: A new `V128` with the updated lane.
    def with_f32(lane : Int, val : Float32) : V128
      with_u32(lane, val.unsafe_as(UInt32))
    end

    # Returns a copy of this vector with 64-bit float *lane* (`0..1`) replaced
    # by *val*.
    #
    # - *lane*: Zero-based 64-bit lane index (`0..1`).
    # - *val*: New `Float64` lane value.
    # - Returns: A new `V128` with the updated lane.
    def with_f64(lane : Int, val : Float64) : V128
      with_u64(lane, val.unsafe_as(UInt64))
    end

    # --- Constructors from lane generators ---

    # Builds a `V128` by yielding each unsigned 8-bit lane index `0..15` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..15`), expecting a `UInt8`.
    # - Returns: The constructed `V128`.
    #
    # ```
    # v = Awsm::Runtime::V128.build_u8 { |i| i.to_u8 }
    # v.u8(5) # => 5_u8
    # ```
    def self.build_u8(& : Int32 -> UInt8) : V128
      lo = 0_u64
      hi = 0_u64
      8.times { |i| lo |= (yield i).to_u64 << (i * 8) }
      8.times { |i| hi |= (yield i + 8).to_u64 << (i * 8) }
      new(lo, hi)
    end

    # Builds a `V128` by yielding each signed 8-bit lane index `0..15` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..15`), expecting an `Int8`.
    # - Returns: The constructed `V128`.
    def self.build_i8(& : Int32 -> Int8) : V128
      build_u8 { |i| (yield i).unsafe_as(UInt8) }
    end

    # Builds a `V128` by yielding each unsigned 16-bit lane index `0..7` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..7`), expecting a `UInt16`.
    # - Returns: The constructed `V128`.
    def self.build_u16(& : Int32 -> UInt16) : V128
      lo = 0_u64
      hi = 0_u64
      4.times { |i| lo |= (yield i).to_u64 << (i * 16) }
      4.times { |i| hi |= (yield i + 4).to_u64 << (i * 16) }
      new(lo, hi)
    end

    # Builds a `V128` by yielding each signed 16-bit lane index `0..7` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..7`), expecting an `Int16`.
    # - Returns: The constructed `V128`.
    def self.build_i16(& : Int32 -> Int16) : V128
      build_u16 { |i| (yield i).unsafe_as(UInt16) }
    end

    # Builds a `V128` by yielding each unsigned 32-bit lane index `0..3` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..3`), expecting a `UInt32`.
    # - Returns: The constructed `V128`.
    def self.build_u32(& : Int32 -> UInt32) : V128
      lo = (yield 0).to_u64 | ((yield 1).to_u64 << 32)
      hi = (yield 2).to_u64 | ((yield 3).to_u64 << 32)
      new(lo, hi)
    end

    # Builds a `V128` by yielding each signed 32-bit lane index `0..3` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..3`), expecting an `Int32`.
    # - Returns: The constructed `V128`.
    def self.build_i32(& : Int32 -> Int32) : V128
      build_u32 { |i| (yield i).unsafe_as(UInt32) }
    end

    # Builds a `V128` by yielding each unsigned 64-bit lane index `0..1` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..1`), expecting a `UInt64`.
    # - Returns: The constructed `V128`.
    def self.build_u64(& : Int32 -> UInt64) : V128
      new(yield(0), yield(1))
    end

    # Builds a `V128` by yielding each signed 64-bit lane index `0..1` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..1`), expecting an `Int64`.
    # - Returns: The constructed `V128`.
    def self.build_i64(& : Int32 -> Int64) : V128
      new((yield 0).unsafe_as(UInt64), (yield 1).unsafe_as(UInt64))
    end

    # Builds a `V128` by yielding each 32-bit float lane index `0..3` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..3`), expecting a `Float32`.
    # - Returns: The constructed `V128`.
    def self.build_f32(& : Int32 -> Float32) : V128
      build_u32 { |i| (yield i).unsafe_as(UInt32) }
    end

    # Builds a `V128` by yielding each 64-bit float lane index `0..1` to the
    # block.
    #
    # - Yields: Lane index `Int32` (`0..1`), expecting a `Float64`.
    # - Returns: The constructed `V128`.
    def self.build_f64(& : Int32 -> Float64) : V128
      build_u64 { |i| (yield i).unsafe_as(UInt64) }
    end

    # --- Splat constructors ---

    # Creates a `V128` with *v* replicated across all 16 signed 8-bit lanes
    # (`i8x16.splat`).
    #
    # - *v*: `Int8` value to broadcast.
    # - Returns: The splatted `V128`.
    def self.splat_i8(v : Int8) : V128
      b = v.unsafe_as(UInt8).to_u64
      w = b | (b << 8) | (b << 16) | (b << 24) | (b << 32) | (b << 40) | (b << 48) | (b << 56)
      new(w, w)
    end

    # Creates a `V128` with *v* replicated across all 8 signed 16-bit lanes
    # (`i16x8.splat`).
    #
    # - *v*: `Int16` value to broadcast.
    # - Returns: The splatted `V128`.
    def self.splat_i16(v : Int16) : V128
      u = v.unsafe_as(UInt16).to_u64
      w = u | (u << 16) | (u << 32) | (u << 48)
      new(w, w)
    end

    # Creates a `V128` with *v* replicated across all 4 signed 32-bit lanes
    # (`i32x4.splat`).
    #
    # - *v*: `Int32` value to broadcast.
    # - Returns: The splatted `V128`.
    #
    # ```
    # v = Awsm::Runtime::V128.splat_i32(7)
    # v.i32(3) # => 7
    # ```
    def self.splat_i32(v : Int32) : V128
      u = v.unsafe_as(UInt32).to_u64
      w = u | (u << 32)
      new(w, w)
    end

    # Creates a `V128` with *v* replicated across both signed 64-bit lanes
    # (`i64x2.splat`).
    #
    # - *v*: `Int64` value to broadcast.
    # - Returns: The splatted `V128`.
    def self.splat_i64(v : Int64) : V128
      u = v.unsafe_as(UInt64)
      new(u, u)
    end

    # Creates a `V128` with *v* replicated across all 4 `Float32` lanes
    # (`f32x4.splat`).
    #
    # - *v*: `Float32` value to broadcast.
    # - Returns: The splatted `V128`.
    def self.splat_f32(v : Float32) : V128
      splat_i32(v.unsafe_as(Int32))
    end

    # Creates a `V128` with *v* replicated across both `Float64` lanes
    # (`f64x2.splat`).
    #
    # - *v*: `Float64` value to broadcast.
    # - Returns: The splatted `V128`.
    def self.splat_f64(v : Float64) : V128
      splat_i64(v.unsafe_as(Int64))
    end

    # --- Bitwise ops ---

    # Returns the bitwise NOT (`v128.not`) of this vector.
    #
    # - Returns: A new `V128` with every bit inverted.
    def bit_not : V128
      V128.new(~@lo, ~@hi)
    end

    # Returns the bitwise AND (`v128.and`) of this vector and *other*.
    #
    # - *other*: Right-hand `V128` operand.
    # - Returns: A new `V128`.
    def bit_and(other : V128) : V128
      V128.new(@lo & other.lo, @hi & other.hi)
    end

    # Returns the bitwise AND-NOT (`v128.andnot`, i.e., `self & ~other`) of
    # this vector and *other*.
    #
    # - *other*: Right-hand `V128` operand whose bits are inverted before ANDing.
    # - Returns: A new `V128`.
    def bit_andnot(other : V128) : V128
      V128.new(@lo & ~other.lo, @hi & ~other.hi)
    end

    # Returns the bitwise OR (`v128.or`) of this vector and *other*.
    #
    # - *other*: Right-hand `V128` operand.
    # - Returns: A new `V128`.
    def bit_or(other : V128) : V128
      V128.new(@lo | other.lo, @hi | other.hi)
    end

    # Returns the bitwise XOR (`v128.xor`) of this vector and *other*.
    #
    # - *other*: Right-hand `V128` operand.
    # - Returns: A new `V128`.
    def bit_xor(other : V128) : V128
      V128.new(@lo ^ other.lo, @hi ^ other.hi)
    end

    # Selects bits from `self` where *mask* is 1 and from *other* where *mask*
    # is 0 (`v128.bitselect`).
    #
    # - *other*: Fallback `V128` operand selected where *mask* bits are 0.
    # - *mask*: Bitmask `V128` selecting between `self` and *other*.
    # - Returns: The blended `V128`.
    def bitselect(other : V128, mask : V128) : V128
      V128.new((@lo & mask.lo) | (other.lo & ~mask.lo), (@hi & mask.hi) | (other.hi & ~mask.hi))
    end

    # Returns `true` if any bit in this 128-bit vector is non-zero
    # (`v128.any_true`).
    #
    # - Returns: `true` if `lo != 0` or `hi != 0`, `false` if all bits are zero.
    def any_true? : Bool
      @lo != 0_u64 || @hi != 0_u64
    end

    # Returns `true` if *other* has identical `lo` and `hi` 64-bit words.
    #
    # - *other*: Another `V128` to compare against.
    # - Returns: `true` if bit-identical, `false` otherwise.
    def ==(other : V128) : Bool
      @lo == other.lo && @hi == other.hi
    end

    # Writes a formatted hexadecimal representation `v128(0x..., 0x...)` to *io*.
    #
    # - *io*: Destination output stream.
    # - Returns: `nil`.
    def to_s(io : IO) : Nil
      io << "v128(0x" << @lo.to_s(16).rjust(16, '0') << ", 0x" << @hi.to_s(16).rjust(16, '0') << ")"
    end
  end
end
