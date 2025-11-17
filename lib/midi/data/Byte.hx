package midi.data;

abstract Byte(UInt) from UInt to UInt from Int to Int
{
	/** Least significant 4 bits */
	public var lsb(get, never):Byte;
	/** Most significant 4 bits */
	public var msb(get, never):Byte;
	/** A value between 0.0 and 1.0, where 0xFF is 1.0 */
	public var float(get, never):Float;
	public var hex(get, never):String;
	public var int(get, never):Int;
	
	inline function get_lsb  () return this & 0x0F;
	inline function get_msb  () return this & 0xF0;
	inline function get_float() return this / 0xFF;
	inline function get_hex  () return toString();
	inline function get_uint () return this;
	inline function get_int () return this;
	
	inline public function toString()
	{
		return '0x${StringTools.hex(this)}';
	}
}