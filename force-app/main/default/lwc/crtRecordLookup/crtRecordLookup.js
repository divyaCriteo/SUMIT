// this is clild lwc call from CrtSendCustomEmail SF1-22286
import { LightningElement, api, track } from 'lwc';
import searchQuery from '@salesforce/apex/Crt_RecordLookup_LWCCtrl.searchQuery';

export default class CrtRecordLookup extends LightningElement {
    @api label;
    @api placeholder;
    @track searchKey = '';
    @track searchResults = [];
    @track selectedRecords = [];
    @track dropdownVisible = false;
    @track noResults = false;

    //onsearch
     handleSearchInput(event) {
        this.searchKey = event.target.value;
         if (this.searchKey.length >= 2) {
            searchQuery({ searchString: this.searchKey })
                .then(results => {
                    // Remove already selected records
                    this.searchResults = results
                        .filter(r => !this.selectedRecords.some(sel => sel.Id === r.Id));

                    this.noResults = this.searchResults.length === 0;
                    this.dropdownVisible = true;
                })
                .catch(error => {
                    console.error('Search error:', error);
                    this.searchResults = [];
                    this.dropdownVisible = false;
                    this.noResults = true;
                });
        } else {
            this.searchResults = [];
            this.dropdownVisible = false;
            this.noResults = false;
        }
    }

    //send selected record to parent
    selectRecord(event) {
        const selectedId = event.currentTarget.dataset.id;
        const selectedName = event.currentTarget.dataset.name;
        const selectedEmail = event.currentTarget.dataset.email;

        this.selectedRecords = [
            ...this.selectedRecords,
            { Id: selectedId, Name: selectedName, Email: selectedEmail }
        ];

        const selectedEmails = this.selectedRecords.filter(r => r.Email).map(r => r.Email);
        this.searchKey = '';
        this.dropdownVisible = false;

        this.dispatchEvent(new CustomEvent('recordselection', {
            detail: {selectedValues: this.selectedRecords,
                     selectedEmails : selectedEmails} 
        }));
    }

    // remove if removed from ui and send to parent
    removeRecord(event) {
        const idToRemove = event.currentTarget.dataset.id;
        this.selectedRecords = this.selectedRecords.filter(r => r.Id !== idToRemove);
        const selectedEmails = this.selectedRecords.filter(r => r.Email).map(r => r.Email);

      
        this.dispatchEvent(new CustomEvent('recordselection', {
             detail: {selectedValues: this.selectedRecords,
              selectedEmails : selectedEmails} 
        }));
    }
}