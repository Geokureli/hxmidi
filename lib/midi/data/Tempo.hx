package midi.data;

abstract Tempo(UInt)
{
	inline static var MICROSECONDS_PER_SECOND = 1000000;
	
	public var microsPerQuarter(get, never):UInt;
	public var tempo(get, never):UInt;
	public var bpm(get, never):Float;
	public var bps(get, never):Float;
	
	inline function get_microsPerQuarter() return this;
	inline function get_tempo() return Std.int(this / 24000);
	inline function get_bpm() return 60 * bps;
	inline function get_bps() return MICROSECONDS_PER_SECOND / this;
	
	public function new (microsPerQuarter)
	{
		this = microsPerQuarter;
	}
	
	inline public function toString()
	{
		return '${Math.round(bpm * 100) / 100}bpm';
	}
}