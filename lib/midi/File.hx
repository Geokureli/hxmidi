package midi;

import haxe.io.Bytes;
import midi.data.FileFormat;
import midi.utils.Decoder;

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
	
	inline static public function fromBytes(bytes:Bytes):File
	{
		return Decoder.decodeFile(bytes);
	}
}
