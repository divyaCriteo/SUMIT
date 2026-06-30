trigger AccountTrigger on Account (before insert,after insert,before update, after update,after Delete) { 
    //SF1-25510 added bypass condition for batch apex
if(!Crt_Helper_Account.isTriggerRunning){   
     Crt_Trigger_Service.run();
     }
   
}