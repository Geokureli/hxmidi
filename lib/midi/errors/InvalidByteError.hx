package midi.errors;

import midi.data.Byte;

class InvalidByteError extends haxe.Exception
{
	public final byte:Byte;
	public final type:String;
	public final runningStatus:Null<Byte>;
	
	public function new (byte:Byte, type:String, ?runningStatus:Byte)
	{
		this.byte = byte;
		this.type = type;
		this.runningStatus = runningStatus;
		
		final suffix = runningStatus != null ? ' runningStatus: $runningStatus' : "";
		super('Invalid $type: $byte$suffix');
	}
}