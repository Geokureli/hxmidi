package midi.errors;

import haxe.io.Bytes;
import midi.data.Byte;
import midi.data.MetaEventByte;

class EofError extends haxe.Exception
{
	public final start:UInt;
	public final end:UInt;
	public final max:UInt;
	
	public function new (start, end, max)
	{
		this.start = start;
		this.end = end;
		this.max = max;
		
		super('Unexpected end of file, requested byte range: $start-$end exceeded total: $max');
	}
}