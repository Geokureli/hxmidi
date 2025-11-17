package midi.errors;

import haxe.io.Bytes;
import midi.data.Byte;
import midi.data.MetaEventByte;
import midi.data.RunningStatus;

class RunningStatusError extends haxe.Exception
{
	public final nextByte:Byte;
	public final runningStatus:RunningStatus;
	
	public function new (nextByte:Byte, runningStatus:RunningStatus)
	{
		this.nextByte = nextByte;
		this.runningStatus = runningStatus;
		
		final message = switch (runningStatus)
		{
			case None:
				'Expected status byte, got: $nextByte';
			case Cleared(status, systemStatus):
				'Expected status byte after system status: $systemStatus, got: $nextByte, assuming previous status:$status';
			case Prev(status):
				throw "Internal error handling running status";
		}
		super(message);
	}
}