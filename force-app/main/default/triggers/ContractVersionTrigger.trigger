/*
Trigger Name : ContractVersionTrigger
Description : This Trigger is used to call on Contract Version Object
Author : Madhu Mundra
Updated By: Priyanka Gupta
Updated On: 4-06-2025
*/
trigger ContractVersionTrigger on vlocity_cmt__ContractVersion__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
Crt_Trigger_Service.run();
}