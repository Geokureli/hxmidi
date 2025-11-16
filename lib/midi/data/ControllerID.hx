package midi.data;

import midi.data.Byte;

enum abstract ControllerID(Byte)
{
	var BANK_SELECT         = 0x00;
	var MODULATION_WHEEL    = 0x01;
	var BREATH_CONTOLLER    = 0x02;
	// 0x03 Undefined;
	var FOOT_CONTROLLER     = 0x04;
	var PORTAMENTO_TIME     = 0x05;
	var DATA_ENTRY          = 0x06;
	var MAIN_VOLUME         = 0x07;
	var BALANCE             = 0x08;
	// 0x09 Undefined;
	var PAN                 = 0x0A;
	var CH_0                = 0x0B;
	var EFFECT_1            = 0x0C;
	var EFFECT_2            = 0x0D;
	// 0x0E - 0x0F Undefined
	var GENERAL_PURPOSE_1   = 0x10;
	var GENERAL_PURPOSE_2   = 0x11;
	var GENERAL_PURPOSE_3   = 0x12;
	var GENERAL_PURPOSE_4   = 0x13;
	// 0x14 - 0x1F Undefined
	// 0x20 - 0x3F LSB for Controllers 0-31 (rarely implemented)
	var DAMPER_PEDAL        = 0x40;
	var PORTAMENTO          = 0x41;
	var SOSTENUTO           = 0x42;
	var SOFT_PEDAL          = 0x43;
	var LEGATO_FOOTSWITCH   = 0x44;
	var HOLD_2              = 0x45;
	var SOUND_CONTROLLER_1  = 0x46;// (default: Sound Variation)
	var SOUND_CONTROLLER_2  = 0x47;// (default: Timbre/Harmonic Content)
	var SOUND_CONTROLLER_3  = 0x48;// (default: Release Time)
	var SOUND_CONTROLLER_4  = 0x49;// (default: Attack Time)
	var SOUND_CONTROLLER_5  = 0x4A;// (default: Brightness)
	var SOUND_CONTROLLER_6  = 0x4B;
	var SOUND_CONTROLLER_7  = 0x4C;
	var SOUND_CONTROLLER_8  = 0x4D;
	var SOUND_CONTROLLER_9  = 0x4E;
	var SOUND_CONTROLLER_10 = 0x4F;
	var GENERAL_PURPOSE_5   = 0x50;
	var GENERAL_PURPOSE_6   = 0x51;
	var GENERAL_PURPOSE_7   = 0x52;
	var GENERAL_PURPOSE_8   = 0x53;
    var PORTAMENTO_CONTROL  = 0x54;
	// 0x55 - 0x57 Undefined
    var HI_RES_VELOCITY     = 0x58;
	// 0x59 - 0x5A Undefined
    var EFFECTS_1_DEPTH     = 0x5B;// (previously External Effects Depth)
    var EFFECTS_2_DEPTH     = 0x5C;// (previously Tremolo Depth)
    var EFFECTS_3_DEPTH     = 0x5D;// (previously Chorus Depth)
    var EFFECTS_4_DEPTH     = 0x5E;// (previously Detune Depth)
    var EFFECTS_5_DEPTH     = 0x5F;// (previously Phaser Depth)
    var DATA_INCREMENT      = 0x60;
    var DATA_DECREMENT      = 0x61;
    var NON_REG_PARAM_LSB_1 = 0x62;
    var NON_REG_PARAM_LSB_2 = 0x63;
    var PARAM_LSB_1         = 0x64;
    var PARAM_MSB_2         = 0x65;
	// 0x66 - 0x77 Undefined
	var ALL_SOUND_OFF       = 0x78;
	var RESET_ALL           = 0x79;
	var LOCAL_CONTROL       = 0x7A;
	var ALL_NOTES_OFF       = 0x7B;
	var OMNI_OFF            = 0x7C;
	var OMNI_ON             = 0x7D;
	var MONO_ON             = 0x7E;
	var POLY_ON             = 0x7F;
	
	inline public function new (byte)
	{
		this = byte;
	}
	
	public function toString()
	{
		return names.exists(abstract) ? names[abstract] : this.toString();
	}
	
	static final names:Map<ControllerID, String> = 
		[ BANK_SELECT        => "Bank select"                     
		, MODULATION_WHEEL   => "Modulation wheel"                
		, BREATH_CONTOLLER   => "Breath controller"               
		, FOOT_CONTROLLER    => "Foot controller"                 
		, PORTAMENTO_TIME    => "Portamento time"                 
		, DATA_ENTRY         => "Data entry"                      
		, MAIN_VOLUME        => "Channel volume"                  
		, BALANCE            => "Balance"                         
		, PAN                => "Pan"                             
		, CH_0               => "Expression"                      
		, EFFECT_1           => "Effect control 1"                
		, EFFECT_2           => "Effect control 2"                
		, GENERAL_PURPOSE_1  => "General purpose controller 1"    
		, GENERAL_PURPOSE_2  => "General purpose controller 2"    
		, GENERAL_PURPOSE_3  => "General purpose controller 3"    
		, GENERAL_PURPOSE_4  => "General purpose controller 4"    
		, DAMPER_PEDAL       => "Hold"                            
		, PORTAMENTO         => "Portamento pedal"                
		, SOSTENUTO          => "Sostenuto pedal"                 
		, SOFT_PEDAL         => "Soft pedal"                      
		, LEGATO_FOOTSWITCH  => "legato pedal"                    
		, HOLD_2             => "Hold pedal 2"                    
		, SOUND_CONTROLLER_1 => "Sound controller 1"              
		, SOUND_CONTROLLER_2 => "Sound controller 2"              
		, SOUND_CONTROLLER_3 => "Sound controller 3"              
		, SOUND_CONTROLLER_4 => "Sound controller 4"              
		, SOUND_CONTROLLER_5 => "Sound controller 5"              
		, SOUND_CONTROLLER_6 => "Sound controller 6"              
		, SOUND_CONTROLLER_7 => "Sound controller 7"              
		, SOUND_CONTROLLER_8 => "Sound controller 8"              
		, SOUND_CONTROLLER_9 => "Sound controller 9"              
		, SOUND_CONTROLLER_10=> "Sound controller 10"             
		, GENERAL_PURPOSE_5  => "General purpose controller 5"    
		, GENERAL_PURPOSE_6  => "General purpose controller 6"    
		, GENERAL_PURPOSE_7  => "General purpose controller 7"    
		, GENERAL_PURPOSE_8  => "General purpose controller 8"    
		, PORTAMENTO_CONTROL => "Portamento control"              
		, HI_RES_VELOCITY    => "High resolution velocity prefix" 
		, EFFECTS_1_DEPTH    => "Effect 1 depth"                  
		, EFFECTS_2_DEPTH    => "Effect 2 depth"                  
		, EFFECTS_3_DEPTH    => "Effect 3 depth"                  
		, EFFECTS_4_DEPTH    => "Effect 4 depth"                  
		, EFFECTS_5_DEPTH    => "Effect 5 depth"                  
		, DATA_INCREMENT     => "Data button increment"           
		, DATA_DECREMENT     => "Data button decrement"           
		, NON_REG_PARAM_LSB_1=> "Non-registered parameter"        
		, NON_REG_PARAM_LSB_2=> "Non-registered parameter"        
		, PARAM_LSB_1        => "Registered parameter"            
		, PARAM_MSB_2        => "Registered parameter"            
		, ALL_SOUND_OFF      => "All controllers off"             
		, RESET_ALL          => "All controllers off"             
		, LOCAL_CONTROL      => "Local control"                   
		, ALL_NOTES_OFF      => "All notes off"                   
		, OMNI_OFF           => "Omni mode off"                   
		, OMNI_ON            => "Omni mode on"                    
		, MONO_ON            => "Mono operation and all notes off"
		, POLY_ON            => "Poly operation and all notes off"
		];
}