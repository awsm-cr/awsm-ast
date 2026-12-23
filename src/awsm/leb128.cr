# Top-level namespace for the Awsm WebAssembly toolkit, providing AST
# representations, binary/text encoding utilities, types, and runtime values.
#
# ```
# io = IO::Memory.new
# Awsm::LEB128.write_u32(io, 624485_u32)
# io.rewind
# Awsm::LEB128.read_u32(io) # => 624485_u32
# ```
module Awsm
  # LEB128 (Little Endian Base 128) variable-length integer encoding and
  # decoding utilities.
  #
  # Used extensively in the WebAssembly binary format for compactly encoding
  # integers. Unsigned LEB128 is used for indices, counts, and sizes; signed
  # LEB128 is used for signed integer constants and offsets.
  #
  # ```
  # io = IO::Memory.new
  # Awsm::LEB128.write_signed(io, -123456_i64)
  # io.rewind
  # Awsm::LEB128.read_signed(io) # => -123456_i64
  # ```
  module LEB128
    extend self

    # Decodes an unsigned LEB128-encoded integer from *io* as a `UInt64`.
    #
    # Raises `IO::EOFError` if the stream ends before a terminating byte, or
    # `Exception` if the encoded value exceeds 64 bits.
    #
    # - *io*: Input stream positioned at the first byte of the LEB128 value.
    # - Returns: The decoded unsigned 64-bit integer.
    #
    # ```
    # io = IO::Memory.new(Bytes[0xE5, 0x8E, 0x26])
    # Awsm::LEB128.read_unsigned(io) # => 624485_u64
    # ```
    def read_unsigned(io : IO) : UInt64
      result = 0_u64
      shift = 0

      loop do
        byte = io.read_byte
        raise IO::EOFError.new("Unexpected end of stream while reading unsigned LEB128") if byte.nil?

        result |= ((byte & 0x7F).to_u64 << shift)
        break if (byte & 0x80) == 0

        shift += 7
        raise "LEB128 value too large" if shift >= 64
      end

      result
    end

    # Decodes a signed LEB128-encoded integer from *io* as an `Int64`.
    #
    # Performs two's-complement sign extension when the sign bit of the final
    # byte is set. Raises `IO::EOFError` on unexpected EOF, or `Exception` if
    # the encoded value exceeds 64 bits.
    #
    # - *io*: Input stream positioned at the first byte of the LEB128 value.
    # - Returns: The decoded signed 64-bit integer.
    #
    # ```
    # io = IO::Memory.new(Bytes[0xC0, 0xBB, 0x78])
    # Awsm::LEB128.read_signed(io) # => -123456_i64
    # ```
    def read_signed(io : IO) : Int64
      result = 0_i64
      shift = 0
      byte : UInt8 = 0

      loop do
        b = io.read_byte
        raise IO::EOFError.new("Unexpected end of stream while reading signed LEB128") if b.nil?
        byte = b

        result |= ((byte & 0x7F).to_i64 << shift)
        shift += 7

        break if (byte & 0x80) == 0
        raise "LEB128 value too large" if shift >= 64
      end

      # Sign extend if needed
      if shift < 64 && (byte & 0x40) != 0
        result |= (~0_i64 << shift)
      end

      result
    end

    # Decodes an unsigned LEB128-encoded integer from *io* as a `UInt32`.
    #
    # Raises `Exception` if the decoded value exceeds `UInt32::MAX`.
    #
    # - *io*: Input stream positioned at the LEB128 value.
    # - Returns: The decoded unsigned 32-bit integer.
    #
    # ```
    # io = IO::Memory.new(Bytes[0xE5, 0x8E, 0x26])
    # Awsm::LEB128.read_u32(io) # => 624485_u32
    # ```
    def read_u32(io : IO) : UInt32
      value = read_unsigned(io)
      raise "LEB128 value exceeds UInt32 range" if value > UInt32::MAX
      value.to_u32
    end

    # Decodes an unsigned LEB128-encoded integer from *io* as a `UInt64`.
    #
    # - *io*: Input stream positioned at the LEB128 value.
    # - Returns: The decoded unsigned 64-bit integer.
    def read_u64(io : IO) : UInt64
      read_unsigned(io)
    end

    # Decodes a signed LEB128-encoded integer from *io* as an `Int32`.
    #
    # Raises `Exception` if the decoded value falls outside `Int32::MIN..Int32::MAX`.
    #
    # - *io*: Input stream positioned at the LEB128 value.
    # - Returns: The decoded signed 32-bit integer.
    #
    # ```
    # io = IO::Memory.new(Bytes[0xC0, 0xBB, 0x78])
    # Awsm::LEB128.read_i32(io) # => -123456_i32
    # ```
    def read_i32(io : IO) : Int32
      value = read_signed(io)
      raise "LEB128 value exceeds Int32 range" if value < Int32::MIN || value > Int32::MAX
      value.to_i32
    end

    # Decodes a signed LEB128-encoded integer from *io* as an `Int64`.
    #
    # - *io*: Input stream positioned at the LEB128 value.
    # - Returns: The decoded signed 64-bit integer.
    def read_i64(io : IO) : Int64
      read_signed(io)
    end

    # Encodes an unsigned 64-bit integer *value* as LEB128 and writes the
    # resulting bytes to *io*.
    #
    # - *io*: Destination output stream.
    # - *value*: Unsigned 64-bit integer to encode.
    # - Returns: `nil`.
    #
    # ```
    # io = IO::Memory.new
    # Awsm::LEB128.write_unsigned(io, 624485_u64)
    # io.to_slice # => Bytes[0xE5, 0x8E, 0x26]
    # ```
    def write_unsigned(io : IO, value : UInt64) : Nil
      loop do
        byte = (value & 0x7F).to_u8
        value >>= 7

        if value != 0
          byte |= 0x80
        end

        io.write_byte(byte)
        break if value == 0
      end
    end

    # Encodes a signed 64-bit integer *value* as LEB128 and writes the
    # resulting bytes to *io*.
    #
    # - *io*: Destination output stream.
    # - *value*: Signed 64-bit integer to encode.
    # - Returns: `nil`.
    #
    # ```
    # io = IO::Memory.new
    # Awsm::LEB128.write_signed(io, -123456_i64)
    # io.to_slice # => Bytes[0xC0, 0xBB, 0x78]
    # ```
    def write_signed(io : IO, value : Int64) : Nil
      loop do
        byte = (value & 0x7F).to_u8
        value >>= 7

        # Check if we need more bytes
        if (value == 0 && (byte & 0x40) == 0) || (value == -1 && (byte & 0x40) != 0)
          io.write_byte(byte)
          break
        else
          io.write_byte(byte | 0x80)
        end
      end
    end

    # Encodes a `UInt32` *value* as unsigned LEB128 and writes it to *io*.
    #
    # - *io*: Destination output stream.
    # - *value*: Unsigned 32-bit integer to encode.
    # - Returns: `nil`.
    def write_u32(io : IO, value : UInt32) : Nil
      write_unsigned(io, value.to_u64)
    end

    # Encodes a `UInt64` *value* as unsigned LEB128 and writes it to *io*.
    #
    # - *io*: Destination output stream.
    # - *value*: Unsigned 64-bit integer to encode.
    # - Returns: `nil`.
    def write_u64(io : IO, value : UInt64) : Nil
      write_unsigned(io, value)
    end

    # Encodes an `Int32` *value* as signed LEB128 and writes it to *io*.
    #
    # - *io*: Destination output stream.
    # - *value*: Signed 32-bit integer to encode.
    # - Returns: `nil`.
    def write_i32(io : IO, value : Int32) : Nil
      write_signed(io, value.to_i64)
    end

    # Encodes an `Int64` *value* as signed LEB128 and writes it to *io*.
    #
    # - *io*: Destination output stream.
    # - *value*: Signed 64-bit integer to encode.
    # - Returns: `nil`.
    def write_i64(io : IO, value : Int64) : Nil
      write_signed(io, value)
    end
  end
end
