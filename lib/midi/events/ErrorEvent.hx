package midi.events;

import haxe.Exception;
import haxe.io.Bytes;
import midi.data.Byte;
import midi.data.MetaEventByte;
import midi.data.RunningStatus;
import midi.data.SysExEventByte;
import midi.data.VoiceEventByte;

@:structInit
class ErrorEvent extends haxe.Exception
{
	public final data:ErrorEventData;
	public final runningStatus:Null<Byte>;
	public final bytes:Bytes;
	
	public function new (data, runningStatus, bytes)
	{
		this.data = data;
		this.runningStatus = runningStatus;
		this.bytes = bytes;
		
		super('Error.${dataToString(data)} - { runningStatus: $runningStatus, bytes:${bytes.toHex()} }');
	}
	
	static public function dataToString(data:ErrorEventData)
	{
		return switch data
		{
			case InvalidMetaEvent(byte):
				'InvalidMetaEvent(Invalid meta event byte: $byte)';
			case InvalidSysExEvent(byte):
				'InvalidSysExEvent(Invalid system exclusive event byte: $byte)';
			case InvalidVoiceEvent(byte):
				'InvalidVoiceEvent(Invalid voice event byte: $byte)';
			case InvalidMetaEventData(type, length, data):
				'InvalidMetaEventData(Invalid $type meta event data $length, $data)';
			case ExpectedStatusByte:
				'ExpectedStatusByte(Expected status byte)';
			// case ClearedRunningStatus(next, systemStatus, prevStatus):
			// 	'ClearedRunningStatus(Expected status byte after system status: $systemStatus, got: $next, assuming previous status:$prevStatus)';
			case EndOfFile(start, end, max):
				'EndOfFile(Unexpected end of file, requested byte range: $start-$end exceeded total: $max)';
			case Unhandled(e):
				'Unhandled($e)';
		}
	}
}

enum ErrorEventData
{
	InvalidMetaEventData(type:MetaEventByte, length:UInt, data:Bytes);
	InvalidMetaEvent(byte:Byte);
	InvalidSysExEvent(byte:Byte);
	InvalidVoiceEvent(byte:Byte);
	ExpectedStatusByte;
	// ClearedRunningStatus(byte:Byte, statusByte:Byte, prevStatus:Byte);
	EndOfFile(start:UInt, end:UInt, max:UInt);
	Unhandled(e:Exception);
}