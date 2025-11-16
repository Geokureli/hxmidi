package midi.events;

import midi.data.Byte;
import midi.data.ManufacturerID;
import openfl.utils.ByteArray;

// TODO: figure out the data
enum SysExEvent
{
	SysExStart(event:SysExStartEvent);
	MidiTimeCode;
	SongPosition(data1:Byte, data2:Byte);
	SongSelect(data:Byte);
	TuneRequest;
	SysExEnd;
	TimingClock;
	Start;
	Continue;
	Stop;
	ActiveSensing;
	SystemReset;
}

enum SysExStartEvent
{
	Manufacturer(id:ManufacturerID, data:ByteArray);
	Universal(realTime:Bool, channel:SysExStartEventChannel, data:ByteArray);
}

enum SysExStartEventChannel
{
	All;
	Id(id:UInt);
}