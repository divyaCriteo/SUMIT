import { LightningElement, api, track, wire } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import SAME_AGENCY_AND_CLIENT_CCR from '@salesforce/label/c.crt_ccrSameInAgencyAndClient';
import { getRecord } from 'lightning/uiRecordApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import CONTRACT_VERSION_OBJECT
    from '@salesforce/schema/vlocity_cmt__ContractVersion__c';

const ROLES = {
    COMMERCIAL: 'Commercial',
    INVOICE: 'Receives Invoice',
    PAYMENT: 'Receives Payment reminder'
};

const TYPES = {
    CLIENT: 'Client',
    AGENCY: 'Agency',
    CRITEO: 'Criteo'
};

const INACTIVE_STATUS = 'Inactive';
const INACTIVE_STATUS_MESSAGE = 'Selected contact is inactive. Please choose an active contact.';

const NEW_CONTACT_RECORD_FIELDS = [
    { fieldName: 'Salutation', required: true }, { fieldName: 'AccountId', required: true },
    { fieldName: 'LastName', required: true }, { fieldName: 'Crt_Main_language__c', required: false },
    { fieldName: 'FirstName', required: true }, { fieldName: 'Phone', required: false },
    { fieldName: 'Email', required: true }, { fieldName: 'Crt_Seniority_Level__c', required: true },
    { fieldName: 'Title', required: true }, { fieldName: 'Crt_Notes__c', required: false },
    { fieldName: 'MailingCountry', required: false }, { fieldName: 'MailingStreet', required: false },
    { fieldName: 'MailingPostalCode', required: false }, { fieldName: 'MailingCity', required: false },
    { fieldName: 'MailingState', required: false }
];

export default class CrtOmniScriptCCRPreview extends OmniscriptBaseMixin(LightningElement) {
    @track contactMap = {};
    @track billOption = '';
    _omniData;
    @track contractVersionId = '';
    @track sameAsInvoiceByType = {
        [TYPES.CLIENT]: true,
        [TYPES.AGENCY]: true
    };
    recordTypeId;
    objectInfo;
    @track isCGrowth = false;

    @wire(getRecord, {
        recordId: '$contractVersionId',
        fields: ['vlocity_cmt__ContractVersion__c.RecordTypeId']
    })
    wiredContractVersion({ data, error }) {
        if (data) {
            this.recordTypeId = data.fields.RecordTypeId.value;
            this.updateCGrowthFlag();
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getObjectInfo, {
        objectApiName: CONTRACT_VERSION_OBJECT
    })
    wiredObjectInfo({ data, error }) {
        if (data) {
            this.objectInfo = data;
            this.updateCGrowthFlag();
        } else if (error) {
            console.error(error);
        }
    }

    updateCGrowthFlag() {
        if (!this.objectInfo || !this.recordTypeId) {
            return;
        }
        const rtInfo = Object.values(
            this.objectInfo.recordTypeInfos
        ).find(
            rt => rt.recordTypeId === this.recordTypeId
        );
        this.isCGrowth = rtInfo?.name === 'Operational CGrowth';
    }

    FIELD_CONFIG = [
        { type: TYPES.CLIENT, role: ROLES.COMMERCIAL, label: 'Commercial Contact', objectApiName: 'Contact', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'true', },
        { type: TYPES.CLIENT, role: ROLES.INVOICE, label: 'Receives Invoice', objectApiName: 'Contact', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'true' },
        { type: TYPES.CLIENT, role: ROLES.PAYMENT, label: 'Payment Reminder', objectApiName: 'Contact', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'true' },
        { type: TYPES.AGENCY, role: ROLES.COMMERCIAL, label: 'Commercial Contact', objectApiName: 'Contact', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'true' },
        { type: TYPES.AGENCY, role: ROLES.INVOICE, label: 'Receives Invoice', objectApiName: 'Contact', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'true' },
        { type: TYPES.AGENCY, role: ROLES.PAYMENT, label: 'Payment Reminder', objectApiName: 'Contact', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'true' },
        { type: TYPES.CRITEO, role: ROLES.COMMERCIAL, label: 'Criteo Commercial Contact', objectApiName: 'User', searchFieldApiName: 'Name', fieldsToReturn: 'Email, Name', allowNew: 'false' }
    ].map(cfg => ({
        ...cfg,
        ...(cfg.objectApiName === 'Contact'
            ? { newRecordFields: NEW_CONTACT_RECORD_FIELDS, filterField: 'vlocity_cmt__Status__c', filterValue: 'Active' }
            : {})
    }));

    connectedCallback() {
        if (this.omniData) {
            this.handleDataImport(this.omniData);
        }
    }

    renderedCallback() {
        this.applyStatusValidityToInputs();
    }

    @api
    get omniData() {
        return this._omniData;
    }

    set omniData(val) {
        if (val && Object.keys(val).length > 0 && (val.ExistingCCRs || val.Crt_Send_Bill_Option__c)) {
            this._omniData = val;
            this.handleDataImport(val);
        } else {
            // Ignoring empty or partial update to prevent flickering.
        }
    }

    handleDataImport(data) {
        if (!data) return;
        if (data.Crt_Send_Bill_Option__c) {
            this.billOption = data.Crt_Send_Bill_Option__c;
        }

        // Capture Contract Version Id if present in context
        this.contractVersionId = data.ContractVersionId || data.Crt_Contract_Version || data.Crt_Contract_Version__c || this.contractVersionId;
        const newMap = {};

        //Criteo Commercial Contacts
        const toArray = value => {
            if (!value) return [];
            return Array.isArray(value) ? value : [value];
        };

        const accountTeamMembers = toArray(
            data?.AccountTeamMembers ||
            data?.ContractContext?.AccountTeamMembers
        );

        const accountStrategist = accountTeamMembers.find(
            member => member.TeamMemberRole === 'Account Strategist'
        );

        const agencyManager = accountTeamMembers.find(
            member => member.TeamMemberRole === 'Agency Manager'
        );

        const salesUser = accountTeamMembers.find(
            member => member.TeamMemberRole === 'Sales'
        );

        const fallbackCriteoMember =
            accountStrategist ||
            agencyManager ||
            salesUser ||
            null;

        const criteoContactId =
            data.Crt_Criteo_Commercial_Contact__c ||
            data.CriteoCommercialContactId ||
            fallbackCriteoMember?.UserId ||
            null;

        const criteoContactName =
            data.CriteoCommercialContactName ||
            fallbackCriteoMember?.UserName ||
            '';

        const criteoContactEmail =
            data.CriteoCommercialContactEmail ||
            fallbackCriteoMember?.UserEmail ||
            '';

        //Direct OA Primary Contact
        const directOaPrimaryContact = toArray(
            data?.OpportunityRecord ||
            data?.ContractContext?.OpportunityRecord
        );

        const primaryContact =
            directOaPrimaryContact.find(
                contact =>
                    contact?.PrimaryContactId &&
                    contact?.PrimaryContactStatus === 'Active'
            ) || null;

        const clientContactId =
            primaryContact?.PrimaryContactId ||
            data.ClientCommercialContactId ||
            data?.ContractContext?.ClientCommercialContactId ||
            null;

        const clientContactName =
            primaryContact?.PrimaryContactName ||
            data.ClientCommercialContactName ||
            data?.ContractContext?.ClientCommercialContactName ||
            '';

        const clientContactEmail =
            primaryContact?.PrimaryContactEmail ||
            data.ClientCommercialContactEmail ||
            data?.ContractContext?.ClientCommercialContactEmail ||
            '';

        //Agency Primary Contact
        const agencyPrimaryContacts = toArray(
            data?.OpportunityRecord ||
            data?.ContractContext?.OpportunityRecord
        );

        const agencyPrimaryContact =
            agencyPrimaryContacts.find(
                contact =>
                    contact?.AgencyPrimaryContactId &&
                    contact?.AgencyPrimaryContactStatus === 'Active'
            ) || null;

        const agencyCommercialContactId =
            agencyPrimaryContact?.AgencyPrimaryContactId ||
            data.AgencyCommercialContactId ||
            data?.ContractContext?.AgencyCommercialContactId ||
            null;

        const agencyCommercialContactName =
            agencyPrimaryContact?.AgencyPrimaryContactName ||
            data.AgencyCommercialContactName ||
            data?.ContractContext?.AgencyCommercialContactName ||
            '';

        const agencyCommercialContactEmail =
            agencyPrimaryContact?.AgencyPrimaryContactEmail ||
            data.AgencyCommercialContactEmail ||
            data?.ContractContext?.AgencyCommercialContactEmail ||
            '';


        // PRE POPULATE CLIENT COMMERCIAL
        if (clientContactId) {
            this.setContactInMap(
                newMap,
                TYPES.CLIENT,
                ROLES.COMMERCIAL,
                clientContactId,
                clientContactEmail,
                clientContactName
            );
        }

        // PRE POPULATE AGENCY COMMERCIAL
        if (agencyCommercialContactId) {
            this.setContactInMap(
                newMap,
                TYPES.AGENCY,
                ROLES.COMMERCIAL,
                agencyCommercialContactId,
                agencyCommercialContactEmail,
                agencyCommercialContactName
            );
        }

        // CRITEO COMMERCIAL
        if (criteoContactId) {
            this.setContactInMap(
                newMap,
                TYPES.CRITEO,
                ROLES.COMMERCIAL,
                criteoContactId,
                criteoContactEmail,
                criteoContactName
            );
        }

        //===================
        //EXISTING CCR LOGIC
        //====================
        const existingCcrs = this.normalizeExistingCcrs(
            data?.ExistingCCRs || data?.ContractContext?.ExistingCCRs || []
        );

        const shouldAutopopulateInvoicePayment = existingCcrs.length === 0;

        if (shouldAutopopulateInvoicePayment) {

            const asArray = value => {
                if (!value) return [];
                return Array.isArray(value) ? value : [value];
            };

            const OA_ACR = asArray(data?.ContractContext?.OA_ACR || data?.OA_ACR);
            const CLE_ACR = asArray(data?.ContractContext?.CLE_ACR || data?.CLE_ACR);
            const IOA_ACR = asArray(data?.ContractContext?.IOA_ACR || data?.IOA_ACR);
            const ALE_ACR = asArray(data?.ContractContext?.ALE_ACR || data?.ALE_ACR);

            const getLatestByRole = (acrs, role) =>
                acrs
                    .filter(acr => (acr.Roles || '').toLowerCase().includes(role.toLowerCase()))
                    .sort((a, b) => new Date(b.CreatedDate) - new Date(a.CreatedDate))[0];

            const setAutoContact = (type, role, acr) => {
                if (!acr?.ContactId) return;

                this.setContactInMap(
                    newMap,
                    type,
                    role,
                    acr.ContactId,
                    acr.ContactEmail,
                    acr.ContactName
                );
            };

            const clientBill =
                getLatestByRole(OA_ACR, 'Bill Contact') ||
                getLatestByRole(CLE_ACR, 'Bill Contact');

            const clientPayment =
                getLatestByRole(OA_ACR, 'Receives Payment reminder') ||
                getLatestByRole(CLE_ACR, 'Receives Payment reminder');


            const agencyBill =
                getLatestByRole(IOA_ACR, 'Bill Contact') ||
                getLatestByRole(ALE_ACR, 'Bill Contact');

            const agencyPayment =
                getLatestByRole(IOA_ACR, 'Receives Payment reminder') ||
                getLatestByRole(ALE_ACR, 'Receives Payment reminder');

            setAutoContact(TYPES.CLIENT, ROLES.INVOICE, clientBill);
            setAutoContact(TYPES.CLIENT, ROLES.PAYMENT, clientPayment);

            setAutoContact(TYPES.AGENCY, ROLES.INVOICE, agencyBill);
            setAutoContact(TYPES.AGENCY, ROLES.PAYMENT, agencyPayment);


            this.sameAsInvoiceByType = {
                ...this.sameAsInvoiceByType,
                [TYPES.CLIENT]:
                    clientBill?.ContactId && clientPayment?.ContactId
                        ? clientBill.ContactId === clientPayment.ContactId
                        : false,

                [TYPES.AGENCY]:
                    agencyBill?.ContactId && agencyPayment?.ContactId
                        ? agencyBill.ContactId === agencyPayment.ContactId
                        : false
            };
        }




        /*      if (criteoContactId) {
                  this.setContactInMap(
                      newMap,
                      TYPES.CRITEO,
                      ROLES.COMMERCIAL,
                      criteoContactId,
                      criteoContactEmail,
                      criteoContactName
                  );
              }
          */
        if (data.Crt_Criteo_Commercial_Contact__c) {
            this.setContactInMap(
                newMap,
                TYPES.CRITEO,
                ROLES.COMMERCIAL,
                data.Crt_Criteo_Commercial_Contact__c,
                data.CriteoCommercialContactEmail,
                data.CriteoCommercialContactName
            );
        }

        // ================
        // 2. EXISTING CCRs
        // ================
        this.normalizeExistingCcrs(data?.ExistingCCRs || data?.ContractContext?.ExistingCCRs || []).forEach(ccr => {

            if (!ccr.Role) return;
            ccr.Role.split(';').forEach(singleRole => {
                const cleanRole = singleRole.trim();
                if (!Object.values(ROLES).includes(cleanRole)) return;
                this.setContactInMap(
                    newMap,
                    ccr.Type,
                    cleanRole,
                    ccr.ContactId,
                    ccr.Email,
                    ccr.PlainRecordName,
                    ccr.Status
                );
            });
        });

        // When existing CCRs are present, show the Payment Reminder row
        // whenever Roles include "Receives Payment reminder"
        if (!shouldAutopopulateInvoicePayment) {
            const updatedSameAsInvoice = { ...this.sameAsInvoiceByType };

            [TYPES.CLIENT, TYPES.AGENCY].forEach(type => {
                const invoice = newMap[`${type}_${ROLES.INVOICE}`];
                const payment = newMap[`${type}_${ROLES.PAYMENT}`];

                updatedSameAsInvoice[type] =
                    !payment?.id ||
                    payment.id === invoice?.id;
            });

            this.sameAsInvoiceByType = updatedSameAsInvoice;
        }

        // ================
        // 3. Update only if there are changes
        // ================
        this.contactMap = { ...newMap };

        this.syncWithOmniScript();
    }

    setContactInMap(map, type, role, id, email, renderedName, status) {
        map[`${type}_${role}`] = { id, email, type, role, renderedName, status };
    }

    normalizeExistingCcrs(existingCcrs) {
        if (!existingCcrs) {
            return [];
        }

        const list = Array.isArray(existingCcrs) ? existingCcrs : [existingCcrs];
        return list.filter(Boolean);
    }

    handleLookupChange(event) {
        const { type, role } = event.currentTarget.dataset;
        const selected = event.detail;

        if (!type || !role || !selected?.Id) {
            return;
        }

        const key = `${type}_${role}`;

        const updatedContactMap = {
            ...this.contactMap,
            [key]: {
                id: selected.Id,
                email: selected.Email,
                type,
                role,
                renderedName: selected.Name,
                status: selected.Status
            }
        };

        this.contactMap = updatedContactMap;

        if (
            type === TYPES.CLIENT ||
            type === TYPES.AGENCY
        ) {
            const invoice = updatedContactMap[`${type}_${ROLES.INVOICE}`];
            const payment = updatedContactMap[`${type}_${ROLES.PAYMENT}`];

            this.sameAsInvoiceByType = {
                ...this.sameAsInvoiceByType,
                [type]:
                    !payment?.id ||
                    payment.id === invoice?.id
            };
        }

        this.syncWithOmniScript();
    }

    handleLookupClear(event) {
        const { type, role } = event.currentTarget.dataset;
        if (!type || !role) { return; }
        const key = `${type}_${role}`;
        if (!this.contactMap[key]) { return; }

        const updated = { ...this.contactMap };
        delete updated[key];
        this.contactMap = updated;

        this.syncWithOmniScript();
    }

    buildCcrUpserts(contacts) {
        const existingCcrs = this.normalizeExistingCcrs(this.omniData?.ExistingCCRs);
        const contactToCcrIdMap = existingCcrs?.reduce((acc, ccr) => {
            if (ccr.ContactId) {
                acc[`${ccr.Type}|${ccr.ContactId}`] = ccr.Id;
            }
            return acc;
        }, {}) || {};

        const groupedContacts = this.groupCcrUpserts(contacts);

        return groupedContacts
            .map(c => ({
                Id: contactToCcrIdMap[`${c.type}|${c.id}`] || null,
                ContactId: c.id,
                Type: c.type,
                Role: c.role,
                ContractVersionId: this.contractVersionId,
                ContactEmail: c.email
            }));
    }

    calculateCcrIdsToRemove(existingCcrs, upserts) {
        const existing = this.normalizeExistingCcrs(existingCcrs);
        if (!existing.length) return [];
        const existingIds = existing.map(e => e.Id).filter(Boolean);
        const kept = new Set((upserts || []).map(u => u.Id).filter(Boolean));
        return existingIds.filter(id => !kept.has(id));
    }

    groupCcrUpserts(contacts) {
        const grouped = Object.values(
            contacts
                .filter(c => c.type !== TYPES.CRITEO)
                .reduce((acc, c) => {
                    const contactTypeKey = `${c.type}|${c.id}`;

                    if (!acc[contactTypeKey]) {
                        acc[contactTypeKey] = { ...c };
                    } else {
                        const currentRoles = acc[contactTypeKey].role;
                        if (!currentRoles.includes(c.role)) {
                            acc[contactTypeKey].role = `${currentRoles}; ${c.role}`;
                        }
                    }

                    return acc;
                }, {})
        );
        return grouped;
    }


    buildContractVersionUpdate(contactMap, contractVersionId) {
        const criteoKey = `${TYPES.CRITEO}_${ROLES.COMMERCIAL}`;
        const criteoContactId = contactMap[criteoKey]?.id;
        return (criteoContactId && contractVersionId)
            ? { Id: contractVersionId, Crt_Criteo_Commercial_Contact__c: criteoContactId }
            : null;
    }

    get sections() {
        return this.buildSections(this.billOption, this.contactMap);
    }

    isInactiveStatus(status) {
        return typeof status === 'string' && status.trim().toLowerCase() === INACTIVE_STATUS.toLowerCase();
    }

    getStatusErrorByKey(key) {
        const contact = this.contactMap?.[key];
        return contact?.id && this.isInactiveStatus(contact.status) ? INACTIVE_STATUS_MESSAGE : '';
    }

    applyStatusValidityToInputs() {
        const emailInputs = this.template.querySelectorAll('lightning-input[data-key]');
        emailInputs.forEach(input => {
            const message = this.getStatusErrorByKey(input.dataset.key);
            input.setCustomValidity(message);
            input.reportValidity();
        });
    }

    buildSections(billOption, contactMap) {
        const config = [
            { show: billOption.includes('Client'), title: 'Client Contacts', type: TYPES.CLIENT },
            { show: billOption.includes('Agency'), title: 'Agency Contacts', type: TYPES.AGENCY },
            { show: true, title: 'Criteo Contacts', type: TYPES.CRITEO }
        ];

        return config
            .filter(section => section.show)
            .map(section => {
                const invoiceKey = `${section.type}_${ROLES.INVOICE}`;
                const paymentKey = `${section.type}_${ROLES.PAYMENT}`;

                const invoiceContact = contactMap[invoiceKey];
                const paymentContact = contactMap[paymentKey];

                const isSupportedType = [TYPES.CLIENT, TYPES.AGENCY].includes(section.type);

                const showSameAsInvoiceCheckbox = this.isCGrowth && isSupportedType && 
                    (
                        !paymentContact?.id ||
                        paymentContact.id === invoiceContact?.id
                    );

                return {
                    title: section.title,
                    type: section.type,
                    sameAsInvoice: this.sameAsInvoiceByType[section.type],
                    showSameAsInvoiceCheckbox,

                    fields: this.FIELD_CONFIG
                        .filter(field => {
                            if (this.isCGrowth && field.role === ROLES.PAYMENT && this.sameAsInvoiceByType[field.type]) {
                                return false;
                            }
                            return field.type === section.type;
                        })
                        .map(field => {
                            const key = `${field.type}_${field.role}`;
                            const hasInactiveStatus = this.isInactiveStatus(contactMap[key]?.status);

                            return {
                                ...field,
                                key,
                                email: contactMap[key]?.email || '',
                                contactName: contactMap[key]?.renderedName || '',
                                hasInactiveStatus,
                                statusErrorMessage: hasInactiveStatus
                                    ? INACTIVE_STATUS_MESSAGE
                                    : ''
                            };
                        })
                };
            });
    }
    getContactsForSave() {
        const contacts = Object.values(this.contactMap).filter(con => con.id);

        if (!this.isCGrowth) {
            return contacts;
        }

        const contactsToSave = [...contacts];

        [TYPES.CLIENT, TYPES.AGENCY].forEach(type => {
            if (!this.sameAsInvoiceByType[type]) return;

            const invoiceKey = `${type}_${ROLES.INVOICE}`;
            const paymentKey = `${type}_${ROLES.PAYMENT}`;

            const invoiceContact = this.contactMap[invoiceKey];
            const paymentAlreadyExists = this.contactMap[paymentKey];

            if (invoiceContact?.id && !paymentAlreadyExists?.id) {
                contactsToSave.push({
                    ...invoiceContact,
                    role: ROLES.PAYMENT
                });
            }
        });

        return contactsToSave;
    }

    validateContacts(billOption, contactMap) {
        const requiredTypes = [];
        if (billOption && billOption.includes('Client')) requiredTypes.push(TYPES.CLIENT);
        if (billOption && billOption.includes('Agency')) requiredTypes.push(TYPES.AGENCY);
        requiredTypes.push(TYPES.CRITEO);

        const missing = {};

        requiredTypes.forEach(type => {
            const requiredFields = this.FIELD_CONFIG.filter(f => f.type === type);
            const missingRoles = requiredFields
                .filter(f => {
                    if (f.role === ROLES.PAYMENT && this.sameAsInvoiceByType[type]) {
                        return false;
                    }
                    const key = `${f.type}_${f.role}`;
                    return !contactMap[key]?.id;
                })
                .map(f => f.role);

            if (missingRoles.length) {
                missing[type] = missingRoles;
            }
        });

        const clientIds = new Set(
            Object.entries(contactMap)
                .filter(([key, val]) => key.startsWith(`${TYPES.CLIENT}_`) && val?.id)
                .map(([_, val]) => val.id)
        );

        const agencyConflict = Object.entries(contactMap)
            .filter(([key, val]) => key.startsWith(`${TYPES.AGENCY}_`) && val?.id)
            .some(([_, val]) => clientIds.has(val.id));

        if (agencyConflict) {
            return {
                IsValid: false,
                InvalidStateMessage: SAME_AGENCY_AND_CLIENT_CCR
            };
        }

        const inactiveContacts = Object.values(contactMap || {})
            .filter(contact => contact?.id && this.isInactiveStatus(contact.status));

        const messages = [];

        if (Object.keys(missing).length > 0) {
            const details = Object.entries(missing)
                .map(([type, roles]) => `${type}: ${roles.join(', ')}`)
                .join(' , ');
            messages.push('All contacts are mandatory, you need to select contacts for: ' + details);
        }

        if (inactiveContacts.length > 0) {
            messages.push(INACTIVE_STATUS_MESSAGE);
        }

        return {
            IsValid: messages.length === 0,
            InvalidStateMessage: messages.join(' | ')
        };
    }


    @api
    checkValidity() {
        const validity = this.validateContacts(this.billOption, this.contactMap);

        if (validity.IsValid) {
            return { isValid: true };
        } else {
            return {
                isValid: false,
                errorMessage: validity.InvalidStateMessage || '.'
            };
        }
    }

    syncWithOmniScript() {
        const contacts = this.getContactsForSave();
        const CCRUpserts = this.buildCcrUpserts(contacts);

        const ContractVersionUpdate = this.buildContractVersionUpdate(this.contactMap, this.contractVersionId);
        const CCRIdsToRemove = this.calculateCcrIdsToRemove(this.omniData?.ExistingCCRs, CCRUpserts);
        const ValidityState = this.validateContacts(this.billOption, this.contactMap);

        this.omniUpdateDataJson({ CCRUpserts, ContractVersionUpdate, CCRIdsToRemove, ValidityState });
    }

    handleSameAsInvoiceChange(event) {
        const type = event.target.dataset.type;
        const checked = event.target.checked;

        this.sameAsInvoiceByType = {
            ...this.sameAsInvoiceByType,
            [type]: checked
        };

        if (checked) {
            const paymentKey = `${type}_${ROLES.PAYMENT}`;

            const updatedContactMap = { ...this.contactMap };
            delete updatedContactMap[paymentKey];

            this.contactMap = updatedContactMap;
        }

        this.syncWithOmniScript();
    }
}