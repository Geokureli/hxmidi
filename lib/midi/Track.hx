package midi;

import flash.utils.ByteArray;
import midi.events.Event;
import midi.utils.Decoder;

class Track
{
	public final events:Array<Event>;
	
	public function new (events:Array<Event>)
	{
		this.events = events;
	}
	
	public function toString ()
	{
		return 'Track{ events:\n[\n\t${events.join("\n\t")}\n])]';
	}
	
	static public function fromBytes(data:ByteArray)
	{
		return Decoder.decodeTrack(cast data);
	}
}
