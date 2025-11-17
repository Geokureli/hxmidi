package midi.errors;

import haxe.io.Bytes;
import midi.data.Byte;
import midi.data.MetaEventByte;

class MetaEventSizeError extends haxe.Exception
{
	public final type:MetaEventByte;
	public final length:UInt;
	public final data:Bytes;
	
	public function new (type, length, data:Bytes)
	{
		this.type = type;
		this.length = length;
		this.data = data;
		
		super('Unexpected SysEx.$type length: $length, data:${data.toHex()}');
	}
}