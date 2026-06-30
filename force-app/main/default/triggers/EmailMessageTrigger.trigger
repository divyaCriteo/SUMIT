/**
 * @description       : Trigger for EmailMessage Object
 * @author            : Sunny Singh (Salesforce)
 * @last modified on  : 28-08-2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   28-08-2025   Sunny Singh (Salesforce)          SF1-24131
 * 2.0   04-06-2026   Mallesh Gavara(LTM)               SF1-24131
**/

trigger EmailMessageTrigger on EmailMessage (before insert) {
	Crt_Trigger_Service.run();
}