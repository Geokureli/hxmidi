package midi.data;

import haxe.io.Bytes;
import js.html.ErrorEvent;
import midi.events.ErrorEvent;

@:forward
abstract ByteReader(ByteReaderBase) from ByteReaderBase
{
	public var bytes(get, never):Bytes;
	inline function get_bytes() return this.bytes;
	
	public var position(get, set):UInt;
	inline function get_position() return this.position;
	inline function set_position(value) return this.position = value;
	
	public var length(get, never):UInt;
	inline function get_length() return bytes.length;
	
	public var bytesAvailable(get, never):Int;
	inline function get_bytesAvailable()
	{
		return bytes.length - position;
	}
	
	public function new (bytes)
	{
		this = new ByteReaderBase(bytes);
	}
	
	inline public function clamp()
	{
		position = getClamped(position);
	}
	
	public function getClamped(position:UInt)
	{
		if (position < 0)
			position = 0;
		
		if (position >= length)
			position = length - 1;
		
		return position;
	}
	
	public function rangeClamped(start:UInt, ?end:UInt)
	{
		return range(getClamped(start), getClamped(end ?? position));
	}
	
	inline public function range(start:UInt, ?end:UInt)
	{
		return bytes.sub(start, (end ?? position) - start);
	}
	
	inline function assertHas(position:UInt, len:UInt)
	{
		if (position + len > bytes.length)
			throw ErrorEventData.EndOfFile(position, position + len, bytes.length);
	}
	
	@:arrayAccess inline public function get(position:UInt):Byte
	{
		assertHas(position, 1);
		return bytes.get(position);
	}
	
	inline public function read():Byte
	{
		return get(position++);
	}
	
	inline public function readInt7():Int
	{
		return readUInt7();
	}
	
	inline public function readUInt7():Int
	{
		assertHas(position, 1);
		return read() & 0x7F;
	}
	
	inline public function readInt14():Int
	{
		return readUInt14();
	}
	
	inline public function readUInt14():Int
	{
		assertHas(position, 2);
		return (readUInt7() << 7) | readUInt7();
	}
	
	inline public function readInt16():Int
	{
		return readUInt16();
	}
	
	public function readUInt16():UInt
	{
		assertHas(position, 2);
		return (read() << 8) | read();
	}
	
	inline public function readInt24():Int
	{
		return readUInt24();
	}
	
	public function readUInt24():UInt
	{
		assertHas(position, 3);
		return (read() << 16) | (read() << 8) | read();
	}
	
	inline public function readInt():Int
	{
		return readUInt();
	}
	
	public function readUInt():UInt
	{
		assertHas(position, 4);
		return (read() << 24) | (read() << 16) | (read() << 8) | read();
	}
	
	public function readBytes(length = 0)
	{
		assertHas(position, length);
		final result = new ByteReader(bytes.sub(position, length));
		position += length;
		return result;
	}
	
	public function readUtf(length, ?encoding)
	{
		assertHas(position, length);
		final result = bytes.getString(position, length, encoding);
		position += length;
		return result;
	}
	
	public function readVariableLengthUInt():UInt
	{
		final oldPos = position;
		var result = 0;
		while(bytesAvailable > 0)
		{
			final byte = read();
			result = (result << 7) | (byte & 0x7F);
			
			if (byte & 0x80 == 0)
				return result;
		}
		
		throw ErrorEventData.EndOfFile(oldPos, position, bytes.length);
	}
	
	inline public function toHex()
	{
		return bytes.toHex();
	}
	
	inline public function toString()
	{
		return toHex();
	}
	
	#if openfl
	@:from static public function fromByteArray(bytes:openfl.utils.ByteArray)
	{
		final baseBytes = (cast bytes:openfl.utils.ByteArray.ByteArrayData);
		return new ByteReader(baseBytes.sub(0, baseBytes.length));
	}
	#end
	
	@:from static public function fromBytes(bytes:Bytes)
	{
		return new ByteReader(bytes);
	}
}

class ByteReaderBase
{
	public final bytes:Bytes;
	
	public var position:UInt = 0;
	
	public function new (bytes)
	{
		this.bytes = bytes;
	}
}