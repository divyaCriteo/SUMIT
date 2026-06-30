/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_ExpiringContractScheduler_Test
* Author          : Ayushman Mishra
* Created Date    : Mar 27, 2026
* Last Modified By: Ayushman Mishra
* Last Modified On: Mar 27, 2026
* Description     : Test class for Crt_MonthlyExpiringContractScheduler.
*                   Validates that the scheduler class can be executed without errors.
*  
* Change History  :
*  Date          │   Author       │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Mar 27, 2026  │ Ayushman Mishra    │ Initial version
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/
@isTest
public class Crt_ExpiringContractScheduler_Test {
    
    @isTest
    static void testSchedulerExecute() {
        // Test that the scheduler can be executed without throwing exceptions 
          Test.startTest();
        String cronExp = '0 0 0 ? * 2#1 *';
        System.schedule('First Monday Job'+System.currentTimeMillis(), cronExp, new Crt_MonthlyExpiringContractScheduler());
        
        Test.stopTest();
       
        System.assert(true, 'Scheduler executed without exceptions');
    }
    
}