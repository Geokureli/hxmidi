package midi.data;

enum RunningStatus
{
	None;
	
	Prev(status:Byte);
	
	/**
	 * SYSTEM events should clear the running status, but we'll continue and warn
	 * instead of throwing an error. This seems to be what test-running-status-metaevent.mid
	 * wants.
	 */
	Cleared(status:Byte, systemStatus:Byte);
}