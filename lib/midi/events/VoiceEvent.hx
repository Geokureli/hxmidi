package midi.events;

import midi.data.ControllerID;
import midi.data.Pitch;

enum VoiceEvent
{
	NoteOff(channel:UInt, pitch:Pitch, velocity:Int);
	NoteOn(channel:UInt, pitch:Pitch, velocity:Int);
	KeyPressure(channel:UInt, pitch:Pitch, pressure:Int);
	ControlChange(channel:UInt, id:ControllerID, value:Int);
	ProgramChange(channel:UInt, programNumber:Int);
	ChannelPressure(channel:UInt, pressure:Int);
	PitchBend(channel:UInt, value:Int);
}