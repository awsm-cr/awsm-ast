module Awsm
  # Variable-length integer encoding used throughout the binary format.
  #
  # Decoding is strict: an encoding that is longer than the integer's width
  # allows, or whose unused bits are not a proper extension of the value,
  # raises `Error::ParseError`. A stream that ends early raises
  # `Error::UnexpectedEnd`.
  #
  # ```
  # io = IO::Memory.new
  # Awsm::LEB128.write_u32(io, 624_485_u32)
  # io.rewind
  # Awsm::LEB128.read_u32(io) # => 624485
  # ```
  module LEB128
    extend self

    # Decodes an unsigned integer of *bits* bits from the bytes returned by
    # successive calls of the block.
    @[AlwaysInline]
    def decode_unsigned(bits : Int32, & : -> UInt8) : UInt64
      result = 0_u64
      shift = 0
      loop do
        byte = yield
        remaining = bits - shift
        if remaining < 7 && (byte & 0x7F) >> remaining != 0
          raise overflow(byte)
        end
        result |= (byte & 0x7F).to_u64 << shift
        return result if byte < 0x80
        shift += 7
        raise too_long if shift >= bits
      end
    end

    # Decodes a signed integer of *bits* bits from the bytes returned by
    # successive calls of the block.
    @[AlwaysInline]
    def decode_signed(bits : Int32, & : -> UInt8) : Int64
      result = 0_i64
      shift = 0
      loop do
        byte = yield
        remaining = bits - shift
        if remaining < 7
          # The sign bit and everything above it must agree.
          rest = (byte & 0x7F) >> (remaining - 1)
          raise overflow(byte) unless rest == 0 || rest == 0x7F_u8 >> (remaining - 1)
        end
        result |= (byte & 0x7F).to_i64! << shift
        shift += 7
        if byte < 0x80
          result |= -1_i64 << shift if shift < 64 && byte & 0x40 != 0
          return result
        end
        raise too_long if shift >= bits
      end
    end

    private def overflow(byte : UInt8) : Error::ParseError
      byte < 0x80 ? Error::ParseError.new("integer too large") : too_long
    end

    private def too_long : Error::ParseError
      Error::ParseError.new("integer representation too long")
    end

    # Reads an unsigned 32-bit integer.
    def read_u32(io : IO) : UInt32
      decode_unsigned(32) { next_byte(io) }.to_u32
    end

    # Reads an unsigned 64-bit integer.
    def read_u64(io : IO) : UInt64
      decode_unsigned(64) { next_byte(io) }
    end

    # Reads a signed 32-bit integer.
    def read_i32(io : IO) : Int32
      decode_signed(32) { next_byte(io) }.to_i32
    end

    # Reads a signed 64-bit integer.
    def read_i64(io : IO) : Int64
      decode_signed(64) { next_byte(io) }
    end

    private def next_byte(io : IO) : UInt8
      io.read_byte || raise Error::UnexpectedEnd.new("integer")
    end

    # Writes an unsigned integer in the shortest encoding.
    def write_unsigned(io : IO, value : UInt64) : Nil
      while value >= 0x80
        io.write_byte((value & 0x7F).to_u8 | 0x80)
        value >>= 7
      end
      io.write_byte(value.to_u8)
    end

    # Writes a signed integer in the shortest encoding.
    def write_signed(io : IO, value : Int64) : Nil
      until -0x40 <= value < 0x40
        io.write_byte((value & 0x7F).to_u8 | 0x80)
        value >>= 7
      end
      io.write_byte((value & 0x7F).to_u8)
    end

    # Writes an unsigned 32-bit integer.
    def write_u32(io : IO, value : UInt32) : Nil
      write_unsigned(io, value.to_u64)
    end

    # Writes an unsigned 64-bit integer.
    def write_u64(io : IO, value : UInt64) : Nil
      write_unsigned(io, value)
    end

    # Writes a signed 32-bit integer.
    def write_i32(io : IO, value : Int32) : Nil
      write_signed(io, value.to_i64)
    end

    # Writes a signed 64-bit integer.
    def write_i64(io : IO, value : Int64) : Nil
      write_signed(io, value)
    end
  end
end
