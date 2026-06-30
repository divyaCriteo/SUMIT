public with sharing class OpportunityListViewController {

    public List<String> selectedIds {get;set;}

    public OpportunityListViewController(
        ApexPages.StandardSetController controller
    ) {
        selectedIds = new List<String>();

        List<Opportunity> selectedRecords =
            (List<Opportunity>)controller.getSelected();

        for(Opportunity opp : selectedRecords) {
            selectedIds.add(opp.Id);
        }

        System.debug('Selected Opportunity IDs: ' + selectedIds);
    }
}