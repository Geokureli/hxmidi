package midi.data;

enum abstract ManufacturerID(Byte)
{
	var SEQUENTIAL_CIRCUITS = 0x01;
	var BIG_BRIAR           = 0x02;
	var OCTAVE_PLATEAU      = 0x03;
	var MOOG                = 0x04;
	var PASSPORT_DESIGNS    = 0x05;
	var LEXICON             = 0x06;
	var KURZWEIL            = 0x07;
	var FENDER              = 0x08;
	var GULBRANSEN          = 0x09;
	var DELTA_LABS          = 0x0A;
	var SOUND_COMP          = 0x0B;
	var GENERAL_ELECTRO     = 0x0C;
	var TECHMAR             = 0x0D;
	var MATTHEWS_RESEARCH   = 0x0E;
	var OBERHEIM            = 0x10;
	var PAIA                = 0x11;
	var SIMMONS             = 0x12;
	var GENTLE_ELECTRIC     = 0x13;
	var FAIRLIGHT           = 0x14;
	var JL_COOPER           = 0x15;
	var LOWERY              = 0x16;
	var LIN                 = 0x17;
	var EMU                 = 0x18;
	var PEAVEY              = 0x1B;
	var BON_TEMPI           = 0x20;
	var SIEL                = 0x21;
	var SYNTHEAXE           = 0x23;
	var HOHNER              = 0x24;
	var CRUMAR              = 0x25;
	var SOLTON              = 0x26;
	var JELLINGHOUS_MS      = 0x27;
	var CTS                 = 0x28;
	var PPG                 = 0x29;
	var ELKA                = 0x2F;
	var KAWAI               = 0x40;
	var ROLAND              = 0x41;
	var KORG                = 0x42;
	var YAMAHA              = 0x43;
	var CASIO               = 0x44;
	var AKAI                = 0x45;
	// var UNI_NON_REAL_TIME   = 0x7E;
	// var UNI_REAL_TIME       = 0x7F;
	
	inline public function new (byte)
	{
		this = byte;
	}
	
	public function isValid()
	{
		switch abstract
		{
			case SEQUENTIAL_CIRCUITS
				| BIG_BRIAR
				| OCTAVE_PLATEAU
				| MOOG
				| PASSPORT_DESIGNS
				| LEXICON
				| KURZWEIL
				| FENDER
				| GULBRANSEN
				| DELTA_LABS
				| SOUND_COMP
				| GENERAL_ELECTRO
				| TECHMAR
				| MATTHEWS_RESEARCH
				| OBERHEIM
				| PAIA
				| SIMMONS
				| GENTLE_ELECTRIC
				| FAIRLIGHT
				| JL_COOPER
				| LOWERY
				| LIN
				| EMU
				| PEAVEY
				| BON_TEMPI
				| SIEL
				| SYNTHEAXE
				| HOHNER
				| CRUMAR
				| SOLTON
				| JELLINGHOUS_MS
				| CTS
				| PPG
				| ELKA
				| KAWAI
				| ROLAND
				| KORG
				| YAMAHA
				| CASIO
				| AKAI:
			default:
				throw 'Invalid ManufacturerID: $this';
		}
	}
	
	public function toString()
	{
		return switch abstract
		{
			case SEQUENTIAL_CIRCUITS : "Sequential Circuits";
			case BIG_BRIAR           : "Big Briar"          ;
			case OCTAVE_PLATEAU      : "Octave / Plateau"   ;
			case MOOG                : "Moog"               ;
			case PASSPORT_DESIGNS    : "Passport Designs"   ;
			case LEXICON             : "Lexicon"            ;
			case KURZWEIL            : "Kurzweil"           ;
			case FENDER              : "Fender"             ;
			case GULBRANSEN          : "Gulbransen"         ;
			case DELTA_LABS          : "Delta Labs"         ;
			case SOUND_COMP          : "Sound Comp."        ;
			case GENERAL_ELECTRO     : "General Electro"    ;
			case TECHMAR             : "Techmar"            ;
			case MATTHEWS_RESEARCH   : "Matthews Research"  ;
			case OBERHEIM            : "Oberheim"           ;
			case PAIA                : "PAIA"               ;
			case SIMMONS             : "Simmons"            ;
			case GENTLE_ELECTRIC     : "Gentle Electric"    ;
			case FAIRLIGHT           : "Fairlight"          ;
			case JL_COOPER           : "JL Cooper"          ;
			case LOWERY              : "Lowery"             ;
			case LIN                 : "Lin"                ;
			case EMU                 : "Emu"                ;
			case PEAVEY              : "Peavey"             ;
			case BON_TEMPI           : "Bon Tempi"          ;
			case SIEL                : "S.I.E.L."           ;
			case SYNTHEAXE           : "SyntheAxe"          ;
			case HOHNER              : "Hohner"             ;
			case CRUMAR              : "Crumar"             ;
			case SOLTON              : "Solton"             ;
			case JELLINGHOUS_MS      : "Jellinghous Ms"     ;
			case CTS                 : "CTS"                ;
			case PPG                 : "PPG"                ;
			case ELKA                : "Elka"               ;
			case KAWAI               : "Kawai"              ;
			case ROLAND              : "Roland"             ;
			case KORG                : "Korg"               ;
			case YAMAHA              : "Yamaha"             ;
			case CASIO               : "Casio"              ;
			case AKAI                : "Akai"               ;
		}
	}
}






































