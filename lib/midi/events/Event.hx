package midi.events;

import haxe.io.Bytes;
import midi.data.Byte;
import midi.events.ErrorEvent;

using StringTools;

enum EventData
{
	Voice(event:VoiceEvent);
	SysEx(event:SysExEvent);
	Meta(event:MetaEvent);
	Error(event:ErrorEvent);
}

@:structInit
class Event
{
	public final time:UInt;
	public final data:EventData;
	
	public function toString()
	{
		return 'Event[${time} ticks]:${dataToString(data)}';
	}
	
	static public function dataToString(data:EventData)
	{
		// convert each event by hand otherwise the toString() on abstracts like Pitch are ignored
		return switch data
		{
			case Voice(NoteOff(channel, pitch, velocity)):
				'Voice.NoteOff[${channel + 1}]($pitch, $velocity)';
			case Voice(NoteOn(channel, pitch, velocity)):
				'Voice.NoteOn[${channel + 1}]($pitch, $velocity)';
			case Voice(KeyPressure(channel, pitch, pressure)):
				'Voice.KeyPressure[${channel + 1}]($pitch, $pressure)';
			case Voice(ControlChange(channel, id, value)):
				'Voice.ControlChange[${channel + 1}]($id, $value)';
			case Voice(ProgramChange(channel, programNumber)):
				'Voice.ProgramChange[${channel + 1}]($programNumber)';
			case Voice(ChannelPressure(channel, pressure)):
				'Voice.ChannelPressure[${channel + 1}]($pressure)';
			case Voice(PitchBend(channel, value)):
				'Voice.PitchBend[${channel + 1}]($value)';
		
			case SysEx(SysExStart(Universal(false, All, bytes))):
				'SysEx.SysExStart(Universal.NonRealTime[All](0x${bytes.toHex()}))';
			case SysEx(SysExStart(Universal(true, All, bytes))):
				'SysEx.SysExStart(Universal.RealTime[All](0x${bytes.toHex()}))';
			case SysEx(SysExStart(Universal(false, Id(id), bytes))):
				'SysEx.SysExStart(Universal.NonRealTime[${id + 1}](0x${bytes.toHex()}))';
			case SysEx(SysExStart(Universal(true, Id(id), bytes))):
				'SysEx.SysExStart(Universal.RealTime[${id + 1}](0x${bytes.toHex()}))';
			case SysEx(SysExStart(Manufacturer(id, bytes))):
				'SysEx.SysExStart(Manufacturer($id, 0x${bytes.toHex()}))';
			case SysEx(MidiTimeCode(data)):
				'SysEx.MidiTimeCode(${data.hex})';
			case SysEx(SongPosition(data)):
				'SysEx.SongPosition(${data.hex()})';
			case SysEx(SongSelect(data)):
				'SysEx.SongSelect($data)';
			case SysEx(TuneRequest):
				'SysEx.TuneRequest';
			case SysEx(SysExEnd):
				'SysEx.SysExEnd';
			case SysEx(TimingClock):
				'SysEx.TimingClock';
			case SysEx(Start):
				'SysEx.Start';
			case SysEx(Continue):
				'SysEx.Continue';
			case SysEx(Stop):
				'SysEx.Stop';
			case SysEx(ActiveSensing):
				'SysEx.ActiveSensing';
			case SysEx(SystemReset):
				'SysEx.SystemReset';
				
			case Meta(SequenceNumber(num)):
				'Meta.SequenceNumber($num)';
			case Meta(Text(text)):
				'Meta.Text($text)';
			case Meta(Copyright(text)):
				'Meta.Copyright($text)';
			case Meta(TrackName(name)):
				'Meta.TrackName($name)';
			case Meta(InstrumentName(name)):
				'Meta.InstrumentName($name)';
			case Meta(Lyric(text)):
				'Meta.Lyric($text)';
			case Meta(Marker(name)):
				'Meta.Marker($name)';
			case Meta(CuePoint(name)):
				'Meta.CuePoint($name)';
			case Meta(ChannelPrefix(channel)):
				'Meta.ChannelPrefix($channel)';
			case Meta(MidiPort(port)):
				'Meta.MidiPort($port)';
			case Meta(EndOfTrack):
				'Meta.EndOfTrack';
			case Meta(SetTempo(tempo)):
				'Meta.SetTempo($tempo)';
			case Meta(SmpteOffset(hours, minutes, seconds, frames, frameFractions)):
				'Meta.SmpteOffset($hours:$minutes:$seconds:$frames:$frameFractions)';
			case Meta(TimeSignature(numerator, denominator, clocksPerTick, quarterNoteSize)):
				'Meta.TimeSignature($numerator / $denominator, $clocksPerTick, $quarterNoteSize)';
			case Meta(KeySignature(key)):
				'Meta.KeySignature($key)';
			case Meta(SequencerSpecific(id, data)):
				'Meta.SequencerSpecific($id, $data)';
			
			case Error(errorEvent):
				errorEvent.message;
		}
	}
}