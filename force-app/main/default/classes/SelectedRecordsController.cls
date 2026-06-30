public class SelectedRecordsController {
    
    // This string will hold the IDs for the JavaScript script tag
    public String selectedIdsString { get; set; }

    // Constructor accepting the StandardSetController
    public SelectedRecordsController(ApexPages.StandardSetController setController) {
        List<Id> idList = new List<Id>();
        
        // Get the records selected by checkboxes in the List View
        for (SObject record : setController.getSelected()) {
            idList.add(record.Id);
        }
        
        // Join the IDs into a comma-separated format for easy JS array parsing
        selectedIdsString = String.join(idList, ',');
    }
}