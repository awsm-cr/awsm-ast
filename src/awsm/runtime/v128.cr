module Awsm::Runtime
  # 128-bit SIMD vector value (Wasm v128).
  # Stored as two little-endian UInt64 words (16 bytes total, stack-allocated).
  struct V128
    getter lo : UInt64
    getter hi : UInt64

    def initialize(@lo : UInt64 = 0_u64, @hi : UInt64 = 0_u64)
    end

    def self.zero : V128
      new(0_u64, 0_u64)
    end

    def self.from_bytes(bytes : Indexable(UInt8)) : V128
      lo = 0_u64
      hi = 0_u64
      8.times { |i| lo |= bytes[i].to_u64 << (i * 8) }
      8.times { |i| hi |= bytes[i + 8].to_u64 << (i * 8) }
      new(lo, hi)
    end

    def to_bytes : StaticArray(UInt8, 16)
      out = StaticArray(UInt8, 16).new(0_u8)
      8.times { |i| out[i] = ((@lo >> (i * 8)) & 0xFF_u64).to_u8 }
      8.times { |i| out[i + 8] = ((@hi >> (i * 8)) & 0xFF_u64).to_u8 }
      out
    end

    # --- Lane getters / setters ---

    def u8(lane : Int) : UInt8
      if lane < 8
        ((@lo >> (lane * 8)) & 0xFF_u64).to_u8
      else
        ((@hi >> ((lane - 8) * 8)) & 0xFF_u64).to_u8
      end
    end

    def i8(lane : Int) : Int8
      u8(lane).unsafe_as(Int8)
    end

    def u16(lane : Int) : UInt16
      if lane < 4
        ((@lo >> (lane * 16)) & 0xFFFF_u64).to_u16
      else
        ((@hi >> ((lane - 4) * 16)) & 0xFFFF_u64).to_u16
      end
    end

    def i16(lane : Int) : Int16
      u16(lane).unsafe_as(Int16)
    end

    def u32(lane : Int) : UInt32
      case lane
      when 0 then (@lo & 0xFFFF_FFFF_u64).to_u32
      when 1 then (@lo >> 32).to_u32
      when 2 then (@hi & 0xFFFF_FFFF_u64).to_u32
      else        (@hi >> 32).to_u32
      end
    end

    def i32(lane : Int) : Int32
      u32(lane).unsafe_as(Int32)
    end

    def u64(lane : Int) : UInt64
      lane == 0 ? @lo : @hi
    end

    def i64(lane : Int) : Int64
      u64(lane).unsafe_as(Int64)
    end

    def f32(lane : Int) : Float32
      u32(lane).unsafe_as(Float32)
    end

    def f64(lane : Int) : Float64
      u64(lane).unsafe_as(Float64)
    end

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

    def with_u32(lane : Int, val : UInt32) : V128
      case lane
      when 0 then V128.new((@lo & 0xFFFF_FFFF_0000_0000_u64) | val.to_u64, @hi)
      when 1 then V128.new((@lo & 0x0000_0000_FFFF_FFFF_u64) | (val.to_u64 << 32), @hi)
      when 2 then V128.new(@lo, (@hi & 0xFFFF_FFFF_0000_0000_u64) | val.to_u64)
      else        V128.new(@lo, (@hi & 0x0000_0000_FFFF_FFFF_u64) | (val.to_u64 << 32))
      end
    end

    def with_u64(lane : Int, val : UInt64) : V128
      lane == 0 ? V128.new(val, @hi) : V128.new(@lo, val)
    end

    def with_f32(lane : Int, val : Float32) : V128
      with_u32(lane, val.unsafe_as(UInt32))
    end

    def with_f64(lane : Int, val : Float64) : V128
      with_u64(lane, val.unsafe_as(UInt64))
    end

    # --- Constructors from lane generators ---

    def self.build_u8(& : Int32 -> UInt8) : V128
      lo = 0_u64
      hi = 0_u64
      8.times { |i| lo |= (yield i).to_u64 << (i * 8) }
      8.times { |i| hi |= (yield i + 8).to_u64 << (i * 8) }
      new(lo, hi)
    end

    def self.build_i8(& : Int32 -> Int8) : V128
      build_u8 { |i| (yield i).unsafe_as(UInt8) }
    end

    def self.build_u16(& : Int32 -> UInt16) : V128
      lo = 0_u64
      hi = 0_u64
      4.times { |i| lo |= (yield i).to_u64 << (i * 16) }
      4.times { |i| hi |= (yield i + 4).to_u64 << (i * 16) }
      new(lo, hi)
    end

    def self.build_i16(& : Int32 -> Int16) : V128
      build_u16 { |i| (yield i).unsafe_as(UInt16) }
    end

    def self.build_u32(& : Int32 -> UInt32) : V128
      lo = (yield 0).to_u64 | ((yield 1).to_u64 << 32)
      hi = (yield 2).to_u64 | ((yield 3).to_u64 << 32)
      new(lo, hi)
    end

    def self.build_i32(& : Int32 -> Int32) : V128
      build_u32 { |i| (yield i).unsafe_as(UInt32) }
    end

    def self.build_u64(& : Int32 -> UInt64) : V128
      new(yield(0), yield(1))
    end

    def self.build_i64(& : Int32 -> Int64) : V128
      new((yield 0).unsafe_as(UInt64), (yield 1).unsafe_as(UInt64))
    end

    def self.build_f32(& : Int32 -> Float32) : V128
      build_u32 { |i| (yield i).unsafe_as(UInt32) }
    end

    def self.build_f64(& : Int32 -> Float64) : V128
      build_u64 { |i| (yield i).unsafe_as(UInt64) }
    end

    # --- Splat constructors ---

    def self.splat_i8(v : Int8) : V128
      b = v.unsafe_as(UInt8).to_u64
      w = b | (b << 8) | (b << 16) | (b << 24) | (b << 32) | (b << 40) | (b << 48) | (b << 56)
      new(w, w)
    end

    def self.splat_i16(v : Int16) : V128
      u = v.unsafe_as(UInt16).to_u64
      w = u | (u << 16) | (u << 32) | (u << 48)
      new(w, w)
    end

    def self.splat_i32(v : Int32) : V128
      u = v.unsafe_as(UInt32).to_u64
      w = u | (u << 32)
      new(w, w)
    end

    def self.splat_i64(v : Int64) : V128
      u = v.unsafe_as(UInt64)
      new(u, u)
    end

    def self.splat_f32(v : Float32) : V128
      splat_i32(v.unsafe_as(Int32))
    end

    def self.splat_f64(v : Float64) : V128
      splat_i64(v.unsafe_as(Int64))
    end

    # --- Bitwise ops ---

    def bit_not : V128
      V128.new(~@lo, ~@hi)
    end

    def bit_and(other : V128) : V128
      V128.new(@lo & other.lo, @hi & other.hi)
    end

    def bit_andnot(other : V128) : V128
      V128.new(@lo & ~other.lo, @hi & ~other.hi)
    end

    def bit_or(other : V128) : V128
      V128.new(@lo | other.lo, @hi | other.hi)
    end

    def bit_xor(other : V128) : V128
      V128.new(@lo ^ other.lo, @hi ^ other.hi)
    end

    def bitselect(other : V128, mask : V128) : V128
      V128.new((@lo & mask.lo) | (other.lo & ~mask.lo), (@hi & mask.hi) | (other.hi & ~mask.hi))
    end

    def any_true? : Bool
      @lo != 0_u64 || @hi != 0_u64
    end

    def ==(other : V128) : Bool
      @lo == other.lo && @hi == other.hi
    end

    def to_s(io : IO) : Nil
      io << "v128(0x" << @lo.to_s(16).rjust(16, '0') << ", 0x" << @hi.to_s(16).rjust(16, '0') << ")"
    end
  end
end
