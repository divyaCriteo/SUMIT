public with sharing class OpportunityMassActionController {

    private ApexPages.StandardSetController setController;

    public OpportunityMassActionController(
        ApexPages.StandardSetController controller
    ) {
        this.setController = controller;
    }

    public PageReference redirectToOmniScript() {
        String ids = getSelectedIds();

        String url =
            '/apex/vlocity_cmt__OmniScriptUniversalPage'
            + '?OmniScriptType=CRT'
            + '&OmniScriptSubType=OppProductMassUpdate'
            + '&OmniScriptLang=English'
            + '&selectedIds='
            + EncodingUtil.urlEncode(ids, 'UTF-8');

        PageReference pr = new PageReference(url);
        pr.setRedirect(true);

        return pr;
    }

    private String getSelectedIds() {
        String idsParam = ApexPages.currentPage().getParameters().get('selectedIds');

        if (String.isBlank(idsParam)) {
            idsParam = ApexPages.currentPage().getParameters().get('ids');
        }

        if (!String.isBlank(idsParam)) {
            return idsParam;
        }

        List<Opportunity> selectedOpps =
            (List<Opportunity>)setController.getSelected();

        if (selectedOpps == null || selectedOpps.isEmpty()) {
            return '';
        }

        List<String> oppIds = new List<String>();
        for (Opportunity opp : selectedOpps) {
            if (opp != null && opp.Id != null) {
                oppIds.add(opp.Id);
            }
        }

        return String.join(oppIds, ',');
    }
}