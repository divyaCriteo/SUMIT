import { LightningElement, api, track, wire } from 'lwc';
import getMoveImpact from '@salesforce/apex/Crt_MoveBillingContactController.getMoveImpact';
import executeMove from '@salesforce/apex/Crt_MoveBillingContactController.executeMove';
//SF1-29401 - Start - Importing getHeader method to fetch the header value for the modal
import getHeader from '@salesforce/apex/Crt_NewScrModalController.getHeader';
//SF1-29401 - End
export default class CrtMoveBillingContactModal extends LightningElement {
    @track isOpen = false;
    @track selectedRow = null;
    @track moveTargets = [];
    @track selectedTarget = null;
    @track step = 'selectTarget';
    @track impactedData = null;
    @track isLoading = false;
    @track errorMessage = '';
   //SF1-29401 - Start - Adding Fields to be shown on the header
    @api recordId;
    subscriptionLabel = '—';
    directOALabel = '—';
    clientLELabel = '—';
    Who = '—';
    indirectOALabel = '—';
    agencyLELabel = '—';
     //SF1-29401 - End

   @api
    open(row) {
        this.resetState();

        this.selectedRow = row ? { ...row } : null;
        this.moveTargets = this.getMoveTargets(
            this.selectedRow?.source,
            this.selectedRow?.whoReceivesBill,
            this.selectedRow?.contactType
        );
        this.isOpen = true;

    }

    @api
    close() {
        this.resetState();
    }

    resetState() {
        this.isOpen = false;
        this.selectedRow = null;
        this.moveTargets = [];
        this.selectedTarget = null;
        this.step = 'selectTarget';
        this.impactedData = null;
        this.isLoading = false;
        this.errorMessage = '';
    }

    handleTargetChange(event) {
        this.selectedTarget = event.detail.value;
   }

    handleCancel() {
        this.close();
    }

    handleBack() {
        this.step = 'selectTarget';
        this.impactedData = null;
        this.errorMessage = '';
        this.isLoading = false;
    }

    async handleMove() {
      
        if (!this.selectedTarget || !this.selectedRow) {
            return;
        }

        /*if (this.selectedTarget === 'Subscription') {
            const detail = {
                row: this.selectedRow,
                target: this.selectedTarget
            };

            console.log('Direct move flow for Subscription', detail);

            this.dispatchEvent(
                new CustomEvent('directmove', {
                    detail
                })
            );

            return;
        }*/

        await this.prepareImpactedSubscriptionsStep();
    }

    async handleConfirmImpactedMove() {
      /*  const detail = {
            row: this.selectedRow,
            source: this.selectedRow?.source || '',
            target: this.selectedTarget,
            impactedData: this.impactedData,
        };

         this.dispatchEvent(
            new CustomEvent('confirmmove', {
                detail
            })
        );*/

        try {
            this.errorMessage= '';
             this.isLoading=true;
          await executeMove({
                scrId: this.selectedRow.Id,
                target:this.selectedTarget
            });
            this.isLoading=false;
            this.close();
            //Refresh the subscription record page
            window.location.reload();
           
        } catch (error) {
             this.isLoading=false;
            console.log('Apex message:', error?.body?.message);
            this.errorMessage = 'Error in Confirm Move:' +error?.body?.message;

        }
          

      
    }

    async prepareImpactedSubscriptionsStep() {
        this.isLoading = true;
        this.errorMessage = '';
        this.impactedData = null;

        try {
            const result = await getMoveImpact({
                scrId: this.selectedRow?.Id,
                target: this.selectedTarget
            });

            this.impactedData = result;
            this.step = 'impactedSubscriptions';
        } catch (error) {
            console.log('Error loading move impact', error);
            this.errorMessage =
                error?.body?.message ||
                error?.message ||
                'Failed to load impacted subscriptions.';
        } finally {
            this.isLoading = false;
        }
    }

    getMoveTargets(source, whoReceivesBill,contactType) {
    if (!source || typeof source !== 'string') {
        return [];
    }

    if (!contactType || typeof contactType !== 'string') {
        return [];
    }

    const sources = this.parseSourceTokens(source);
    const targets = new Set();

    const isOnlySubscription =
        sources.length === 1 && sources.includes('Subscription');
    const contactTypeValue = contactType;

    // Who receives the bill matters ONLY when Source = Subscription
    if (isOnlySubscription) {
        //const billOption = this.normalizeBillOption(whoReceivesBill);
            if (contactTypeValue === 'Direct') {
                targets.add('Client LE');
                targets.add('Direct OA');
            } else  if (contactTypeValue === 'Indirect') {
                targets.add('Agency LE');
                targets.add('Indirect OA');
            } 
        
        

        sources.forEach(src => targets.delete(src));
        return [...targets];
    }

    // Standard rules for non-Subscription sources
    sources.forEach(src => {
        if (src === 'Agency LE' && contactTypeValue === 'Indirect') {
            targets.add('Subscription');
            targets.add('Indirect OA');
        } else if (src === 'Indirect OA' && contactTypeValue === 'Indirect') {
            targets.add('Subscription');
            targets.add('Agency LE');    
        } else if (src === 'Direct OA' && contactTypeValue === 'Direct') {
            targets.add('Subscription');
            targets.add('Client LE');
        } else if (src === 'Client LE' && contactTypeValue === 'Direct') {
            targets.add('Subscription');
            targets.add('Direct OA');
        }
    });

    // exclude values already present in Source
    sources.forEach(src => targets.delete(src));

        return [...targets];
    }
    parseSourceTokens(source) {
        return String(source)
            .split(/[;,|]/)
            .map(item => item.trim())
            .filter(Boolean);
    }

    normalizeBillOption(value) {
        const normalized = String(value || '').trim();

        if (
            normalized === 'Client only' ||
            normalized === 'Agency only' ||
            normalized === 'Client & Agency'
        ) {
            return normalized;
        }

        return normalized;
    }


    get targetOptions() {
        return (this.moveTargets || []).map(item => ({
            label: item,
            value: item
        }));
    }

    get hasSelectedRow() {
        return !!this.selectedRow;
    }

    get hasTargetOptions() {
        return (this.moveTargets || []).length > 0;
    }

    get isTargetDisabled() {
        return !this.hasTargetOptions;
    }

    get isMoveDisabled() {
        return !this.selectedTarget;
    }

    get isSelectTargetStep() {
        return this.step === 'selectTarget';
    }

    get isImpactedSubscriptionsStep() {
        return this.step === 'impactedSubscriptions';
    }

    get isConfirmImpactedMoveDisabled() {
        return this.isLoading;
    }

    get hasError() {
        return !!this.errorMessage;
    }

    get hasImpactedData() {
        return !!this.impactedData;
    }

    get hasRemoveFromRows() {
        return (this.impactedData?.removeFrom || []).length > 0;
    }

    get hasAddToRows() {
        return (this.impactedData?.addTo || []).length > 0;
    }

    get removeFromRows() {
        return this.impactedData?.removeFrom || [];
    }

    get addToRows() {
        return this.impactedData?.addTo || [];
    }

    get contactName() {
        return this.selectedRow?.contactName || '';
    }

    get contactEmail() {
        return this.selectedRow?.contactEmail || '';
    }

    get contactType() {
        return this.selectedRow?.contactType || '';
    }

    get source() {
        return this.selectedRow?.source || '';
    }

    get scrName() {
        return this.selectedRow?.scrName || '';
    }

    get impactedTitle() {
        return this.impactedData?.title || '';
    }
    get whoReceivesBill() {
        return this.selectedRow?.whoReceivesBill || '';
    }

    //SF1-29401 - Start - Adding wired method to fetch the header values for the modal
    @wire(getHeader, { subscriptionId: '$recordId' })
    wiredHeader({ data, error }) {
        if (data) {
            this.subscriptionLabel = data.subscriptionName || '—';
            this.Who = data.whoReceivesBill || '—';
            this.directOALabel = data.directOAName || '—';
            this.indirectOALabel = data.indirectOAName || '—';
            this.clientLELabel = data.clientLEName || '—';
            this.agencyLELabel = data.agencyLEName || '—';
        } else if (error) {
            console.error('wiredHeader error', JSON.stringify(error));
        }
    }
    //SF1-29401 - End
}