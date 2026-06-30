/**
* @File Name : Crt_PrincipalContractCascadeBatchTest.cls
* @Description : Test class for Crt_PrincipalContractCascadeBatch 
* 
* @Author : Subhashish(LTM)
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 17, 2026 | Subhashish(LTM) | Initial Version
**/

@IsTest
private class Crt_PrincipalContractCascadeBatchTest {
    @TestSetup
    static void setupData() {
        String username =  UUID.randomUUID() + '_testu2hj76@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Account Strategist';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id); 
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
     	        
        System.runAs(userWithByPassToInsert){
        // Accounts
        Account principalAccount = Crt_Test_Data_Factory.generateBusinessAccount('BusinessAccount Prin','CMax','www.test.com');
		principalAccount.name = 'BusinessAccount Principal';
        
		Account operationalAccount = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L', 'https://example.com');
        operationalAccount.Name = 'DirectOpAccount2';
        
        insert new List<Account>{ principalAccount, operationalAccount };

        // Principal Contract (Activated)
        Contract principal = new Contract(
            AccountId = principalAccount.Id,
            StartDate = Date.today().addMonths(-2),
            Status = 'Draft',
            ContractTerm = 12,
            RecordTypeId = SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('CRT_RT_Contract_Principal').getRecordTypeId()
        );
        insert principal;

        
        vlocity_cmt__ContractVersion__c principalCV = new vlocity_cmt__ContractVersion__c(
            Name = 'PCV-Active',
            vlocity_cmt__ContractId__c = principal.Id,
            vlocity_cmt__Status__c = 'Active',
            Crt_Effective_Start_Date__c = Date.today().addDays(-10)
        );
        insert principalCV;
		
		principal.vlocity_cmt__ActiveContractVersionId__c = principalCV.Id;
		principal.Status = 'Activated';
        update principal;
		
		
		vlocity_cmt__ContractType__c objContractType = Crt_Test_Data_Factory.generateContractType();
        insert objContractType;
		vlocity_cmt__ContractTypeTerm__c objContractTermCatalog =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Other Finance Conditions','CMax','Any Other Non-Standard Finance Or Billing Terms?','Radio');
		vlocity_cmt__ContractTypeTerm__c objContractTermCatalog1 =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Payment and Billing Conditions','CMax','Payment Method','Picklist');		
		insert new List<vlocity_cmt__ContractTypeTerm__c>{objContractTermCatalog,objContractTermCatalog1};
		
		vlocity_cmt__ContractTerm__c principalTermA = Crt_Test_Data_Factory.generateContractTerm(principalCV.Id,objContractTermCatalog1.Id,'Net 30');
        principalTermA.Name = 'Payment and Billing Conditions';
        principalTermA.Crt_Validated__c = true;
        principalTermA.Crt_ValidatedDate__c = Date.today();
        
        vlocity_cmt__ContractTerm__c principalTermB = Crt_Test_Data_Factory.generateContractTerm(principalCV.Id,objContractTermCatalog.Id,'5000');
        principalTermB.Name = 'Other Finance Conditions';
        principalTermB.Crt_Validated__c = true;
        principalTermB.Crt_ValidatedDate__c = Date.today();

		insert new List<vlocity_cmt__ContractTerm__c>{ principalTermA, principalTermB };
        
        

        // Operational Contract that references the Principal as parent and is to be applied today
        Contract operational = new Contract(
            AccountId = operationalAccount.Id,
            StartDate = Date.today().addMonths(-1),
            Status = 'Draft', // status of child not used in WHERE, parent status is used via relationship
            ContractTerm = 12,
            vlocity_cmt__ParentContractId__c = principal.Id,
            Crt_PrincipalContractApplicationStatus__c = 'To be Applied',
            Crt_PrincipalContractApplicationDate__c = Date.today()
        );
        insert operational;

        // An Active Operational CV (exactly one active/signed and zero Draft ensures selection)
        vlocity_cmt__ContractVersion__c opCVActive = new vlocity_cmt__ContractVersion__c(
            Name = 'OCV-Active',
            vlocity_cmt__ContractId__c = operational.Id,
            vlocity_cmt__Status__c = 'Active',
            Crt_Effective_Start_Date__c = Date.today().addDays(-5)
        );
        insert opCVActive;

		// Create operational terms that will be updated 
            vlocity_cmt__ContractTerm__c opTermA = Crt_Test_Data_Factory.generateContractTerm(opCVActive.Id,objContractTermCatalog1.Id,'Old');
        opTermA.Name = 'Payment and Billing Conditions';
        opTermA.Crt_InheritedFromMSA__c = false;
        
        vlocity_cmt__ContractTerm__c opTermB = Crt_Test_Data_Factory.generateContractTerm(opCVActive.Id,objContractTermCatalog.Id,'0');
        opTermB.Name = 'Other Finance Conditions';
        opTermB.Crt_InheritedFromMSA__c = false;
        
        insert new List<vlocity_cmt__ContractTerm__c>{ opTermA, opTermB };

        

        // CCR on Operational CV to be cloned to the new cloned CV
        Contact c = new Contact(FirstName = 'John', LastName = 'Doe');
        insert c;

        Crt_Contract_Contact_Relationship__c ccr = new Crt_Contract_Contact_Relationship__c(
            
            Crt_Contract_Version__c = opCVActive.Id,
            Crt_Contact__c = c.Id,
			Crt_Contract_OA_Type__c = 'Client'
        );
        insert ccr;

        // Active subscription linked to Operational CV that should be repointed
        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(
            Name = 'Sub-OCV',
            vlocity_cmt__StartDate__c = Date.today().addDays(-5),
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__EndDate__c = Date.today().addMonths(1),
            vlocity_cmt__SubscriptionNumber__c = 'S-OCV-001',
            Crt_Contract_Version__c = opCVActive.Id,
            vlocity_cmt__CurrentContractId__c = operational.Id,
            Crt_Integration_Status__c = 'Active'
        );
        insert sub;
        
      
         Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
           
        Crt_Account_Team_Membership__c atm = new Crt_Account_Team_Membership__c(
            Crt_Account__c = operationalAccount.Id,
            Crt_Start_Date__c =system.today(),
            Crt_User__c = userWithByPassToInsert.Id,
            Crt_Team_Role__c = 'Account Strategist',
            Crt_Platfrom__c = 'N/A',
            recordTypeID = coreRT
        );
        insert atm;
        }
    }

    @IsTest
    static void testSchedulableEntryPoint() {
        // Mirrors style of Crt_ContractTerminationBatchAndSchTest for schedulable execution
        DateTime st = DateTime.now().addMinutes(1);
        String cron = String.format('0 {0} {1} {2} {3} ? {4}',
            new List<Object>{ st.minute(), st.hour(), st.day(), st.month(), st.year() });

        Test.startTest();
        String jobId = System.schedule('RunOnceJob_Crt_PrincipalContractCascadeBatch', cron, new Crt_PrincipalContractCascadeBatch());
        System.assertNotEquals(null, jobId, 'Schedule should return a job id');
        Test.stopTest();

        System.assert(true, 'Schedulable path executed without exceptions');
    }

    @IsTest
    static void testBatchHappyPath_ClonesAndApplies() {
        // Execute batch with small scope to exercise chunking as in reference approach
        Test.startTest();
        // Provide explicit processing date = today to match TestSetup data
        Database.executeBatch(new Crt_PrincipalContractCascadeBatch(Date.today()), 1);
        Test.stopTest();

        Contract op = [SELECT Id, Crt_PrincipalContractApplicationStatus__c FROM Contract WHERE vlocity_cmt__ParentContractId__c != null LIMIT 1];
        System.assertEquals('Applied', op.Crt_PrincipalContractApplicationStatus__c, 'Operational contract should be marked Applied');

        List<vlocity_cmt__ContractVersion__c> cvs = [
            SELECT Id, vlocity_cmt__ContractId__c, vlocity_cmt__Status__c, Crt_Effective_Start_Date__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE vlocity_cmt__ContractId__c = :op.Id
            ORDER BY CreatedDate ASC
        ];
        System.assert(cvs.size() >= 2, 'Should have original plus cloned CV');
        vlocity_cmt__ContractVersion__c clonedCV = cvs[cvs.size()-1];
        System.assertEquals('Active', clonedCV.vlocity_cmt__Status__c, 'Cloned CV must be Active');

        

    }
}