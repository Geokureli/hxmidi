package midi;

import flash.utils.ByteArray;
import midi.data.FileFormat;

class File
{
	public final format:FileFormat;
	public final division:UInt;
	public final tracks:Array<Track>;
	
	public function new (format, division, ?tracks)
	{
		this.format = format;
		this.division = division;
		this.tracks = tracks ?? [];
	}
	
	public function toString()
	{
		return 'File{ format: $format | division: $division | tracks:\n\t[${tracks.join("\n\t")}] }';
	}
	
	static public function fromBytes(data:ByteArray):File
	{
		throw "fromBytes not implemeted";
	}
}
