@IsTest
public class Crt_Helper_EmailNotificationsTest {

    @TestSetup
    static void setupData() {
        Group g = new Group(
            Name = 'TestGroup',
            DeveloperName = 'TestGroup',
            DoesIncludeBosses = false,
            Type = 'Regular'
        );
        insert g;

        GroupMember gm = new GroupMember(GroupId = g.Id, UserOrGroupId = UserInfo.getUserId());
        insert gm;
    }

    @IsTest
    static void testGetTemplates() {
        Map<String, EmailTemplate> t = Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates();

        System.assertEquals(5, t.size(), 'Should load all 4 templates');
        System.assert(t.containsKey(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REQUEST_TEMPLATE),
            'Should contain request template');
        System.assert(t.containsKey(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_ACCEPT_TEMPLATE),
            'Should contain accept template');
        System.assert(t.containsKey(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REJECT_TEMPLATE),
            'Should contain reject template');
        System.assert(t.containsKey(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_RECALL_TEMPLATE),
            'Should contain recall template');
        System.assert(t.containsKey(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REASSIGN_TEMPLATE),
            'Should contain reassign template');
    }

    @IsTest
    static void testGetUserIdsForGroups() {
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = 'TestGroup' LIMIT 1].Id;

        Map<Id, List<Id>> result = Crt_Helper_EmailNotifications.getUserIdsForGroups(new Set<Id>{ groupId });

        System.assertEquals(1, result.size(), 'Should have 1 group');
        System.assertEquals(1, result.get(groupId).size(), 'Group should have 1 user');
    }

    @IsTest
    static void testMergeTemplateBody() {
        String body = 'Hello {!name}, contract {!cv}';
        Map<String, String> mergeFields = new Map<String, String>{
            '{!name}' => 'Batman',
            '{!cv}'   => 'CV-101'
        };

        String merged = Crt_Helper_EmailNotifications.mergeTemplateBody(body, mergeFields);

        System.assertEquals('Hello Batman, contract CV-101', merged, 'Template body should be merged correctly.');
    }

    @IsTest
    static void testSendSingleEmail() {
        User u = [SELECT Id FROM User LIMIT 1];

        Test.startTest();
        Crt_Helper_EmailNotifications.sendSingleEmail(
            new List<Id>{ u.Id },
            'Subject Test',
            '<p>Hello</p>',
            null
        );
        Test.stopTest();

        System.assertEquals(1, Crt_Helper_EmailNotifications.emailLog.size(), 
            'Should have sent one email notification.');
    }
}