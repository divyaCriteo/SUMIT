/**
 * @description Service class for handling Contract Version operations including status updates,
 * account relationships, billing options, and special amendments.
 */
public inherited sharing class Crt_ContractVersion_Service {
  /**
   * @description Checks if a contract version is a special amendment by comparing effective start dates and billing terms.
   * @param contractVersionIds List of contract version IDs to check
   * @return List of SpecialAmendment objects with contract version IDs and amendment flags
   */
  @InvocableMethod(
    label='Check if Special Amedment'
    description='Accepts CV Id, Returms pair od Id and IfSpecialAmadment flag'
    category='Contract version'
  )
  public static List<SpecialAmendment> checkIfSpecialAmendment(
    List<Id> contractVersionIds
  ) {
    Map<Id, SpecialAmendment> specialAmendmentMap = new Map<Id, SpecialAmendment>();

    Map<Id, vlocity_cmt__ContractVersion__c> currentCvs = new Map<Id, vlocity_cmt__ContractVersion__c>(
      [
        SELECT
          Id,
          vlocity_cmt__ContractId__c,
          vlocity_cmt__ContractId__r.StartDate,
          vlocity_cmt__VersionNumber__c,
          Crt_Effective_Start_Date__c,
          Crt_CVSubType__c
        FROM vlocity_cmt__ContractVersion__c
        WHERE Id IN :contractVersionIds
        WITH SECURITY_ENFORCED
      ]
    );

    Set<Id> currentIdCvs = new Set<Id>();
    Map<Id, Decimal> cvVersionMap = new Map<Id, Decimal>();
    for (vlocity_cmt__ContractVersion__c curCV : currentCvs.values()) {
      currentIdCvs.add(curCV.vlocity_cmt__ContractId__c);
      cvVersionMap.put(
        curCV.vlocity_cmt__ContractId__c,
        curCV.vlocity_cmt__VersionNumber__c - 1
      );
      Boolean isSpecialAmadment =
        curCV.Crt_CVSubType__c != Crt_ContractVersion_ServiceHelper.INITIAL_CONTRACT &&
        curCV.Crt_Effective_Start_Date__c <
        curCV.vlocity_cmt__ContractId__r.StartDate;
      specialAmendmentMap.put(
        curCV.Id,
        new SpecialAmendment(curCV.Id, isSpecialAmadment)
      );
    }

    Map<Id, vlocity_cmt__ContractVersion__c> previousCv = new Map<Id, vlocity_cmt__ContractVersion__c>(
      [
        SELECT
          Id,
          vlocity_cmt__ContractId__c,
          vlocity_cmt__ContractId__r.StartDate,
          vlocity_cmt__VersionNumber__c,
          Crt_Effective_Start_Date__c,
          Crt_CVSubType__c
        FROM vlocity_cmt__ContractVersion__c
        WHERE
          vlocity_cmt__ContractId__c IN :currentIdCvs
          AND vlocity_cmt__VersionNumber__c IN :cvVersionMap.values()
        WITH SECURITY_ENFORCED
      ]
    );
    Set<Id> allPrevCurrCV = new Set<Id>();
    allPrevCurrCV.addAll(specialAmendmentMap.keySet());
    Map<Id, Id> prevCurrentCV = new Map<Id, Id>();
    for (vlocity_cmt__ContractVersion__c curCV : currentCvs.values()) {
      for (vlocity_cmt__ContractVersion__c prevCV : previousCv.values()) {
        allPrevCurrCV.add(prevCV.Id);
        if (
          curCV.vlocity_cmt__ContractId__c == prevCV.vlocity_cmt__ContractId__c
        ) {
          prevCurrentCV.put(prevCV.Id, curCV.Id);
        }
      }
    }

    List<vlocity_cmt__ContractTerm__c> terms = [
      SELECT
        Id,
        vlocity_cmt__ContractVersionId__c,
        Crt_Contract_Term_Value__c,
        Crt_Contract_Term_Catalog__r.Crt_Term_Type__c,
        Crt_Contract_Term_Catalog__r.Crt_Term_Family__c
      FROM vlocity_cmt__ContractTerm__c
      WHERE
        vlocity_cmt__ContractVersionId__c IN :allPrevCurrCV
        AND Crt_Contract_Term_Catalog__r.Crt_Term_Type__c IN :new List<String>{
          Crt_ContractVersion_ServiceHelper.CRT_TERM_TYPE_CRITEO_BILLING_ENTITY
        }
        AND Crt_Contract_Term_Catalog__r.Crt_Term_Family__c = :Crt_ContractVersion_ServiceHelper.CRT_TERM_FAMILY_PAYMENT_BILLING_CONDITIONS
      WITH SECURITY_ENFORCED
    ];
    Map<Id, vlocity_cmt__ContractTerm__c> cvIdToTerm = new Map<Id, vlocity_cmt__ContractTerm__c>();
    for (vlocity_cmt__ContractTerm__c term : terms) {
      cvIdToTerm.put(term.vlocity_cmt__ContractVersionId__c, term);
    }
    for (vlocity_cmt__ContractVersion__c prevCV : previousCv.values()) {
      Id currentId = prevCurrentCV.get(prevCV.Id);
      vlocity_cmt__ContractVersion__c currentCV = currentCvs.get(currentId);
      if (currentId == null ||  currentCV.Crt_CVSubType__c == Crt_ContractVersion_ServiceHelper.INITIAL_CONTRACT) {
        continue;
      }

      vlocity_cmt__ContractTerm__c prevTerm = cvIdToTerm.get(prevCV.Id);
      String prevCvTermValue = prevTerm != null
        ? prevTerm.Crt_Contract_Term_Value__c
        : null;

      vlocity_cmt__ContractTerm__c currTerm = cvIdToTerm.get(currentId);
      String curCvTermValue = currTerm != null
        ? currTerm.Crt_Contract_Term_Value__c
        : null;

      Boolean isSpecialAmadment = prevCvTermValue != curCvTermValue;

      SpecialAmendment existing = specialAmendmentMap.get(currentId);
      if (existing != null && !existing.ifSpecialAmendment) {
        specialAmendmentMap.put(
          currentId,
          new SpecialAmendment(currentId, isSpecialAmadment)
        );
      }
    }
    return specialAmendmentMap.values();
  }

  /**
   * @description Inner class to represent special amendment details for a contract version.
   */
  public with sharing class SpecialAmendment {
    @InvocableVariable(label='CV Id' description='' required=true)
    public Id contractVersionId;

    @InvocableVariable(label='CV Special Amedment' description='' required=true)
    public Boolean ifSpecialAmendment;

    /**
     * @description Constructor for SpecialAmendment.
     * @param cvId Contract version ID
     * @param isSpecialAmadment Flag indicating if it's a special amendment
     */
    SpecialAmendment(Id cvId, Boolean isSpecialAmadment) {
      this.contractVersionId = cvId;
      this.ifSpecialAmendment = isSpecialAmadment;
    }
  }

  /**
   * @description Handles signed contract operations including relationship creation and contract updates.
   * @param newList List of new contract versions
   * @param oldMap Map of old contract versions
   */
  public static void handleSignedContracts(
    List<vlocity_cmt__ContractVersion__c> newList,
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap
  ) {
    if (newList == null || newList.isEmpty()) {
      return;
    }

    if (oldMap == null) {
      oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    }

    List<vlocity_cmt__ContractVersion__c> toProcess = Crt_ContractVersion_ServiceHelper.filterContractVersions(
      newList,
      oldMap
    );
    if (toProcess.isEmpty()) {
      return;
    }

    Map<Id, Contract> contractMap = Crt_ContractVersion_ServiceHelper.fetchContracts(
      toProcess
    );
    if (contractMap.isEmpty()) {
      return;
    }

    Map<Id, vlocity_cmt__ContractVersion__c> fullCVMap = new Map<Id, vlocity_cmt__ContractVersion__c>(
      [
        SELECT
          Id,
          vlocity_cmt__ContractId__c,
          vlocity_cmt__Status__c,
          Crt_Effective_Start_Date__c,
          Crt_CVSubType__c,
          vlocity_cmt__Type__c,
          Crt_Hybrid_Account__c,
          Crt_Language__c
        FROM vlocity_cmt__ContractVersion__c
        WHERE Id IN :toProcess
        WITH SECURITY_ENFORCED
      ]
    );

    Crt_ContractVersion_ServiceHelper.processSignedContracts(
      fullCVMap.values(),
      contractMap
    );
  }

  /**
   * @description Creates or updates AccountContactRelation records for signed contract versions.
   * @param oldMap Map of old contract versions
   * @param newList List of new contract versions
   */
  public static void createUpdateACRforSignedCV(
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap,
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    Set<id> signedContractVersionIds = new Set<id>();

    for (vlocity_cmt__ContractVersion__c cvRec : newList) {
      vlocity_cmt__ContractVersion__c oldRec = oldMap.get(cvRec.Id);
      if (
        oldRec != null &&
        oldRec.vlocity_cmt__Status__c !=
        Crt_ContractVersion_ServiceHelper.STATUS_SIGNED &&
        cvRec.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_SIGNED
      ) {
        signedContractVersionIds.add(cvRec.Id);
      }
    }
    if (signedContractVersionIds.isEmpty()) {
      return;
    }

    Map<id, id> ccrIdVsAccountId = new Map<id, id>();
    Map<id, id> ccrIdVsContactId = new Map<id, id>();

    Crt_ContractVersion_ServiceHelper.buildAccountAndContactMappings(
      signedContractVersionIds,
      ccrIdVsAccountId,
      ccrIdVsContactId
    );

    Map<String, AccountContactRelation> existingACRMap = Crt_ContractVersion_ServiceHelper.getExistingACRs(
      ccrIdVsAccountId,
      ccrIdVsContactId
    );
    List<AccountContactRelation> acrToUpsert = Crt_ContractVersion_ServiceHelper.buildACRRecords(
      ccrIdVsAccountId,
      ccrIdVsContactId,
      existingACRMap
    );

    Crt_ContractVersion_ServiceHelper.upsertACRs(acrToUpsert);
  }

  /**
   * @description Handles changes to the send bill option by cleaning up relationships and syncing subscriptions.
   * @param newList List of new contract versions
   * @param oldMap Map of old contract versions
   */
  public static void handleSendBillOptionChange(
    List<vlocity_cmt__ContractVersion__c> newList,
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap
  ) {
    if (newList == null || newList.isEmpty()) {
      return;
    }

    Map<Id, String> cvIdToNewBill = Crt_ContractVersion_ServiceHelper.collectChangedSendBillValues(
      newList,
      oldMap
    );
    if (cvIdToNewBill.isEmpty()) {
      return;
    }

    Crt_ContractVersion_ServiceHelper.cleanupContractContactRelationships(
      cvIdToNewBill
    );
    Crt_ContractVersion_ServiceHelper.syncSubscriptionsOnBillOptionChange(
      cvIdToNewBill
    );
  }

  /**
   * @description Updates the status of contract versions and related records when a contract is signed.
   * @param oldMap Map of old contract versions
   * @param newList List of new contract versions
   */
  public static void updateStatus(
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap,
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    Map<Id, vlocity_cmt__ContractVersion__c> contractCVMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    List<vlocity_cmt__ContractVersion__c> updateCVList = new List<vlocity_cmt__ContractVersion__c>();
    Map<Id, Quote> updatedCPMap = new Map<Id, Quote>();
    List<Contract> updatedContractList = new List<Contract>();

    for (vlocity_cmt__ContractVersion__c cvRec : newList) {
      vlocity_cmt__ContractVersion__c oldRec = oldMap.get(cvRec.Id);
      final Boolean isSigned =
        cvRec.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_SIGNED &&
        oldRec != null &&
        oldRec.vlocity_cmt__Status__c !=
        Crt_ContractVersion_ServiceHelper.STATUS_SIGNED;
        Boolean isCPGrowth = cvRec.RecordTypeId == Schema.SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName().get(Crt_ContractVersion_ServiceHelper.CRT_RT_CV_OPERATIONAL_CGROWTH).getRecordTypeId();
        final Boolean isPostSignaturePending =
          cvRec.Crt_Sales_Admin_Review__c ==
          Crt_ContractVersion_ServiceHelper.SALES_ADMIN_REVIEW_POST_SIGNATURE_PENDING &&
          oldRec != null &&
          oldRec.Crt_Sales_Admin_Review__c !=
          Crt_ContractVersion_ServiceHelper.SALES_ADMIN_REVIEW_POST_SIGNATURE_PENDING;
        if(isSigned && isCPGrowth && !isPostSignaturePending){
          if (cvRec.CRT_QuoteId__c != null) {
            updatedCPMap.put(cvRec.CRT_QuoteId__c, new Quote(Id = cvRec.CRT_QuoteId__c, Status = Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE));
            }
        }
      final Boolean isValidCriteria =
        cvRec.Crt_CVSubType__c !=
        Crt_ContractVersion_ServiceHelper.INITIAL_CONTRACT && isSigned;
      if (isValidCriteria) {
        contractCVMap.put(cvRec.vlocity_cmt__ContractId__c, cvRec);

        Contract con = new Contract(
          Id = cvRec.vlocity_cmt__ContractId__c,
          vlocity_cmt__ActiveContractVersionId__c = cvRec.Id,
          vlocity_cmt__OpportunityId__c = cvRec.Crt_OpportunityId__c,
          vlocity_cmt__QuoteId__c = cvRec.CRT_QuoteId__c
        );
        updatedContractList.add(con);

      }
    }
    if (contractCVMap != null && !contractCVMap.keySet().isEmpty()) {
      for (vlocity_cmt__ContractVersion__c cv : [
        SELECT Id, vlocity_cmt__ContractId__c, CRT_QuoteId__c,Crt_Effective_Start_Date__c,Crt_Effective_End_Date__c
        FROM vlocity_cmt__ContractVersion__c
        WHERE
          vlocity_cmt__ContractId__c = :contractCVMap.keySet()
          AND ID NOT IN :contractCVMap.values()
          AND vlocity_cmt__Status__c != :Crt_ContractVersion_ServiceHelper.STATUS_INACTIVE
        WITH SYSTEM_MODE
      ]) {
        vlocity_cmt__ContractVersion__c cvRec = new vlocity_cmt__ContractVersion__c(
          Id = cv.Id,
          vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_INACTIVE,
          Crt_IsUserUpdated__c = true
        );
        updateCVList.add(cvRec);

        if (cv.CRT_QuoteId__c != null) {
          updatedCPMap.put(
            cv.CRT_QuoteId__c,
            new Quote(
              Id = cv.CRT_QuoteId__c,
              Status = Crt_ContractVersion_ServiceHelper.STATUS_INACTIVE
            )
          );
        }
      }
    }

    if (!updateCVList.isEmpty()) {
      Database.update(updateCVList, true, AccessLevel.SYSTEM_MODE);
    }
    if (!updatedCPMap.isEmpty()) {
      List<Quote> updatedCPList = updatedCPMap.values();
      Database.update(updatedCPList, true, AccessLevel.SYSTEM_MODE);
    }
    if (!updatedContractList.isEmpty()) {
      Database.update(updatedContractList, true, AccessLevel.SYSTEM_MODE);
    }
  }

  /**
   * @description Overrides contract version status updates when not user-initiated.
   * @param oldMap Map of old contract versions
   * @param newList List of new contract versions
   */
  public static void overrideStatus(
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap,
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    for (vlocity_cmt__ContractVersion__c cv : newList) {
      vlocity_cmt__ContractVersion__c oldRec = oldMap.get(cv.Id);

      final Boolean isInactive =
        cv.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_INACTIVE &&
        oldRec != null &&
        oldRec.vlocity_cmt__Status__c !=
        Crt_ContractVersion_ServiceHelper.STATUS_INACTIVE;
      final Boolean isValidCriteria =
        isInactive && cv.Crt_IsUserUpdated__c == false;
      if (isValidCriteria) {
        cv.vlocity_cmt__Status__c = oldRec.vlocity_cmt__Status__c;
      }
      if (cv.Crt_IsUserUpdated__c) {
        cv.Crt_IsUserUpdated__c = false;
      }
    }
  }

  /**
   * @description Creates account relationships for contract versions based on payor information.
   * @param newList List of new contract versions
   */
  public static void accountLinkCreation(
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    if (newList == null || newList.isEmpty()) {
      return;
    }

    List<vlocity_cmt__ContractVersion__c> toProcess = new List<vlocity_cmt__ContractVersion__c>();

    for (vlocity_cmt__ContractVersion__c cv : newList) {
      if (cv.Id != null) {
        toProcess.add(cv);
      }
    }

    if (toProcess.isEmpty()) {
      return;
    }

    Map<Id, Contract> contractMap = Crt_ContractVersion_ServiceHelper.fetchContracts(
      toProcess
    );
    if (contractMap.isEmpty()) {
      return;
    }

    Set<Id> fromIds = new Set<Id>();
    Set<Id> toIds = new Set<Id>();

    for (Contract c : contractMap.values()) {
      if (c.AccountId != null) {
        fromIds.add(c.AccountId);
      }

      if (
        c.Crt_whoispayor__c ==
        Crt_ContractVersion_ServiceHelper.CONTRACTED_AGENCY
      ) {
        toIds.add(c.Crt_Contracted_Agency__c);
      } else {
        toIds.add(c.Crt_Client_Legal_Entity__c);
      }
    }

    List<Crt_Account_Relationship__c> existing = Crt_ContractVersion_ServiceHelper.fetchAccountRelationships(
      fromIds,
      toIds
    );

    List<Crt_Account_Relationship__c> toInsert = new List<Crt_Account_Relationship__c>();

    for (vlocity_cmt__ContractVersion__c v : toProcess) {
      Contract c = contractMap.get(v.vlocity_cmt__ContractId__c);
      if (c == null) {
        continue;
      }

      Id fromId = c.AccountId;
      Id toId = Crt_ContractVersion_ServiceHelper.resolveEntityId(c);

      if (
        Crt_ContractVersion_ServiceHelper.hasExistingActiveRelationship(
          existing,
          fromId,
          toId
        )
      ) {
        continue;
      }

      toInsert.add(
        Crt_ContractVersion_ServiceHelper.createNewRelationshipLegalEntity(
          fromId,
          toId,
          null
        )
      );
    }

    if (!toInsert.isEmpty()) {
      try {
        Database.insert(toInsert, true, AccessLevel.SYSTEM_MODE);
      } catch (Exception e) {
        Crt_Helper_LogManager.pushError(
          e,
          Crt_ContractVersion_ServiceHelper.CLASS_NAME,
          null
        );
      }
    }
  }

  /**
   * @description Handles account relationships for signed client operational accounts.
   * @param newList List of new contract versions
   * @param oldMap Map of old contract versions
   */
  public static void handleSignedContractsForClientOA(
    List<vlocity_cmt__ContractVersion__c> newList,
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap
  ) {
    if (newList == null || newList.isEmpty()) {
      return;
    }

    List<vlocity_cmt__ContractVersion__c> toProcess = Crt_ContractVersion_ServiceHelper.filterSignedCVs(
      newList,
      oldMap
    );
    if (toProcess.isEmpty()) {
      return;
    }

    Map<Id, Contract> contractMap = Crt_ContractVersion_ServiceHelper.fetchContracts(
      toProcess
    );
    if (contractMap.isEmpty()) {
      return;
    }

    Crt_ContractVersion_ServiceHelper.processClientOARelationships(
      toProcess,
      contractMap
    );
  }

  /**
   * @description Sets payor technical fields on contract versions based on payor country mappings.
   * @param newList List of new contract versions
   */
  public static void setPayorTechnicalFieldsBasedOnPayorCountry(
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    Set<Id> contractIds = new Set<Id>();
    for (vlocity_cmt__ContractVersion__c cv : newList) {
      if (cv.vlocity_cmt__ContractId__c != null) {
        contractIds.add(cv.vlocity_cmt__ContractId__c);
      }
    }
    if (contractIds.isEmpty()) {
      return;
    }

    Map<Id, String> contractIdToCountry = new Map<Id, String>();
    for (Contract c : [
      SELECT Id, Crt_Payor__r.Crt_Country__c
      FROM Contract
      WHERE Id IN :contractIds
    ]) {
      if (
        c.Crt_Payor__r != null &&
        String.isNotBlank(c.Crt_Payor__r.Crt_Country__c)
      ) {
        contractIdToCountry.put(c.Id, c.Crt_Payor__r.Crt_Country__c);
      }
    }
    if (contractIdToCountry.isEmpty()) {
      return;
    }

    Set<String> countries = new Set<String>(contractIdToCountry.values());
    Map<String, Crt_Country_Group_Mapping__mdt> metaMap = new Map<String, Crt_Country_Group_Mapping__mdt>();
    for (Crt_Country_Group_Mapping__mdt meta : [
      SELECT DeveloperName, Crt_Country_Group__c, Crt_Payor_SEPA__c
      FROM Crt_Country_Group_Mapping__mdt
      WHERE DeveloperName IN :countries
      WITH SECURITY_ENFORCED
    ]) {
      metaMap.put(meta.DeveloperName, meta);
    }
    if (metaMap.isEmpty()) {
      return;
    }

    for (vlocity_cmt__ContractVersion__c cv : newList) {
      String country = contractIdToCountry.get(cv.vlocity_cmt__ContractId__c);
      if (country != null && metaMap.containsKey(country)) {
        Crt_Country_Group_Mapping__mdt meta = metaMap.get(country);
        cv.Crt_Payor_Country_Group__c = meta.Crt_Country_Group__c;
        cv.Crt_Payor_SEPA__c = meta.Crt_Payor_SEPA__c;
      }
    }
  }

  /**
   * @description Sets OA country group field on contract versions based on operational account country.
   * @param newList List of new contract versions
   */
  public static void setPayorTechnicalFieldsBasedOnOperationalAccountCountry(
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    Set<Id> quoteIds = new Set<Id>();
    for (vlocity_cmt__ContractVersion__c cv : newList) {
      if (cv.CRT_QuoteId__c != null) {
        quoteIds.add(cv.CRT_QuoteId__c);
      }
    }
    if (quoteIds.isEmpty()) {
      return;
    }

    Map<Id, String> quoteIdToCountry = new Map<Id, String>();
    for (Quote q : [
      SELECT Id, Account.Crt_Country__c
      FROM Quote
      WHERE Id IN :quoteIds
      WITH SECURITY_ENFORCED
    ]) {
      if (q.Account != null && String.isNotBlank(q.Account.Crt_Country__c)) {
        quoteIdToCountry.put(q.Id, q.Account.Crt_Country__c);
      }
    }

    if (quoteIdToCountry.isEmpty()) {
      return;
    }

    Set<String> countries = new Set<String>(quoteIdToCountry.values());
    Map<String, Crt_Country_Group_Mapping__mdt> metaMap = new Map<String, Crt_Country_Group_Mapping__mdt>();
    for (Crt_Country_Group_Mapping__mdt meta : [
      SELECT DeveloperName, Crt_Country_Group__c, Crt_Payor_SEPA__c
      FROM Crt_Country_Group_Mapping__mdt
      WHERE DeveloperName IN :countries
      WITH SECURITY_ENFORCED
    ]) {
      metaMap.put(meta.DeveloperName, meta);
    }
    if (metaMap.isEmpty()) {
      return;
    }

    for (vlocity_cmt__ContractVersion__c cv : newList) {
      String country = quoteIdToCountry.get(cv.CRT_QuoteId__c);
      if (country != null && metaMap.containsKey(country)) {
        Crt_Country_Group_Mapping__mdt meta = metaMap.get(country);
        cv.Crt_OA_Country_Group__c = meta.Crt_Country_Group__c;
      }
    }
  }

  /**
   * @description Configures initial principal contract versions with appropriate record type and effective dates.
   * @param newList List of new contract versions
   */
  public static void handleInitialPrincipalContractVersions(
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    if (newList == null || newList.isEmpty()) {
      return;
    }
    Id cvPrincipalRecordTypeId = SObjectType.vlocity_cmt__ContractVersion__c
      .getRecordTypeInfosByDeveloperName()
      .get(Crt_ContractVersion_ServiceHelper.CRT_RT_CV_PRINCIPAL)
      .getRecordTypeId();

    Set<Id> contractIds = new Set<Id>();
    for (vlocity_cmt__ContractVersion__c version : newList) {
      if (version.vlocity_cmt__ContractId__c != null) {
        contractIds.add(version.vlocity_cmt__ContractId__c);
      }
    }
    if (contractIds.isEmpty()) {
      return;
    }

    Map<Id, Contract> contractMap = new Map<Id, Contract>(
      [
        SELECT Id, RecordType.DeveloperName, StartDate
        FROM Contract
        WHERE Id IN :contractIds
        WITH SECURITY_ENFORCED
      ]
    );
    for (vlocity_cmt__ContractVersion__c version : newList) {
      Contract con = contractMap.get(version.vlocity_cmt__ContractId__c);
      if (
        con.RecordType?.DeveloperName ==
        Crt_ContractVersion_ServiceHelper.CONTRACTRECORDTYPE_CONTRACT_PRINCIPAL
      ) {
        version.RecordTypeId = cvPrincipalRecordTypeId;
        version.vlocity_cmt__Type__c = Crt_ContractVersion_ServiceHelper.CV_TYPE_INITIAL;
        version.Crt_Effective_Start_Date__c = con.StartDate > Date.today()
          ? con.StartDate
          : Date.today();
      }
    }
  }

  /**
   * @description Populates document source field on CYield contract versions.
   * @param newList List of new contract versions
   */
  public static void populateDocumentSourceOnCyield(
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    Id cvCyieldRecordTypeId = SObjectType.vlocity_cmt__ContractVersion__c
      .getRecordTypeInfosByDeveloperName()
      .get(Crt_ContractVersion_ServiceHelper.CRT_RT_CV_OPERATIONAL_CYIELD)
      .getRecordTypeId();

    if (cvCyieldRecordTypeId == null) {
      return;
    }
    Set<Id> contractIds = new Set<Id>();
    for (vlocity_cmt__ContractVersion__c version : newList) {
      if (version.vlocity_cmt__ContractId__c != null) {
        contractIds.add(version.vlocity_cmt__ContractId__c);
      }
    }
    if (contractIds.isEmpty()) {
      return;
    }

    Map<Id, String> contractIdToRtDevName = new Map<Id, String>();
    for (Contract c : [
      SELECT Id, RecordType.DeveloperName
      FROM Contract
      WHERE Id IN :contractIds
      WITH SECURITY_ENFORCED
    ]) {
      contractIdToRtDevName.put(
        c.Id,
        (c.RecordType != null ? c.RecordType.DeveloperName : null)
      );
    }

    for (vlocity_cmt__ContractVersion__c version : newList) {
      String parentRtDevName = contractIdToRtDevName.get(
        version.vlocity_cmt__ContractId__c
      );
      if (
        parentRtDevName ==
        Crt_ContractVersion_ServiceHelper.CONTRACTRECORDTYPE_CONTRACT_CYIELD
      ) {
        version.Crt_Document_Source__c = Crt_ContractVersion_ServiceHelper.THIRD_PARTY_DOCUMENT;
      }
    }
  }

  /**
   * @description Handles effective end date updates for CYield contract versions based on contract duration.
   * @param oldMap Map of old contract versions
   * @param newList List of new contract versions
   */
  public static void handleEffectiveEndDateUpdate(
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap,
    List<vlocity_cmt__ContractVersion__c> newList
  ) {
    if (newList == null || newList.isEmpty()) {
      return;
    }
    if (oldMap == null) {
      oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    }

    Id cvCyieldRecordTypeId = SObjectType.vlocity_cmt__ContractVersion__c
      .getRecordTypeInfosByDeveloperName()
      .get('CRT_RT_ContractVersion_Operational_CYield')
      .getRecordTypeId();
    if (cvCyieldRecordTypeId == null) {
      return;
    }

    Set<Id> cvIds = new Set<Id>();
    for (vlocity_cmt__ContractVersion__c cvNew : newList) {
      if (cvNew.RecordTypeId == cvCyieldRecordTypeId && cvNew.Id != null) {
        cvIds.add(cvNew.Id);
      }
    }
    if (cvIds.isEmpty()) {
      return;
    }

    Map<Id, vlocity_cmt__ContractTerm__c> cvIdToTerm = new Map<Id, vlocity_cmt__ContractTerm__c>();
    for (vlocity_cmt__ContractTerm__c term : [
      SELECT
        Id,
        Name,
        Crt_Contract_Term_Value__c,
        vlocity_cmt__ContractVersionId__c
      FROM vlocity_cmt__ContractTerm__c
      WHERE
        Name = :Crt_ContractVersion_ServiceHelper.CONTRACT_DURATION_MONTHS
        AND vlocity_cmt__ContractVersionId__c IN :cvIds
      WITH SECURITY_ENFORCED
    ]) {
      if (term.vlocity_cmt__ContractVersionId__c != null) {
        cvIdToTerm.put(term.vlocity_cmt__ContractVersionId__c, term);
      }
    }

    Map<Id, Date> contractIdToEndDate = new Map<Id, Date>();

    for (vlocity_cmt__ContractVersion__c cvNew : newList) {
      if (cvNew.RecordTypeId != cvCyieldRecordTypeId) {
        continue;
      }
      vlocity_cmt__ContractVersion__c cvOld = oldMap.get(cvNew.Id);

      Integer durationMonths = null;
      vlocity_cmt__ContractTerm__c term = cvIdToTerm.get(cvNew.Id);
      if (term != null && String.isNotBlank(term.Crt_Contract_Term_Value__c)) {
        try {
          Decimal d = Decimal.valueOf(term.Crt_Contract_Term_Value__c.trim());
          durationMonths = Integer.valueOf(Math.floor(d).intValue());
        } catch (Exception e) {
          Crt_Helper_LogManager.pushError(
            e,
            Crt_ContractVersion_ServiceHelper.CLASS_NAME,
            null
          );
        }
      }

      Boolean startChanged =
        (cvOld != null) &&
        (cvOld.Crt_Effective_Start_Date__c !=
        cvNew.Crt_Effective_Start_Date__c);
      Boolean endChanged =
        (cvOld != null) &&
        (cvOld.Crt_Effective_End_Date__c != cvNew.Crt_Effective_End_Date__c);

      if (
        startChanged &&
        cvNew.Crt_EffectiveEndDateUpdatedManually__c == false &&
        cvNew.Crt_Effective_Start_Date__c != null &&
        durationMonths != null
      ) {
        Date expectedEnd = cvNew.Crt_Effective_Start_Date__c.addMonths(
          durationMonths
        );
        if (cvNew.Crt_Effective_End_Date__c != expectedEnd) {
          cvNew.Crt_Effective_End_Date__c = expectedEnd;
        }
      }

      if (
        cvOld != null &&
        cvNew.Crt_Effective_End_Date__c != cvOld.Crt_Effective_End_Date__c
      ) {
        if (
          cvNew.Crt_Effective_Start_Date__c != null &&
          durationMonths != null
        ) {
          Date expectedEnd = cvNew.Crt_Effective_Start_Date__c.addMonths(
            durationMonths
          );

          if (
            cvNew.Crt_Effective_End_Date__c != expectedEnd &&
            (cvOld == null ||
            cvOld.Crt_Effective_End_Date__c != expectedEnd)
          ) {
            cvNew.Crt_EffectiveEndDateUpdatedManually__c = true;
          }
        } else {
          cvNew.Crt_EffectiveEndDateUpdatedManually__c = true;
        }
      }

      Boolean newIsSignedOrActive = (cvNew.vlocity_cmt__Status__c ==
      Crt_ContractVersion_ServiceHelper.STATUS_SIGNED ||
      cvNew.vlocity_cmt__Status__c ==
      Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE);
      Boolean oldWasSignedOrActive =
        (cvOld != null) &&
        (cvOld.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_SIGNED ||
        cvOld.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE);
      Boolean shouldSyncContractEnd =
        newIsSignedOrActive &&
        (!oldWasSignedOrActive ||
        endChanged ||
        startChanged);

      if (
        shouldSyncContractEnd &&
        cvNew.vlocity_cmt__ContractId__c != null &&
        cvNew.Crt_Effective_End_Date__c != null
      ) {
        contractIdToEndDate.put(
          cvNew.vlocity_cmt__ContractId__c,
          cvNew.Crt_Effective_End_Date__c
        );
      }
    }

    if (!contractIdToEndDate.isEmpty()) {
      List<Contract> cons = new List<Contract>();
      for (Id cId : contractIdToEndDate.keySet()) {
        cons.add(
          new Contract(Id = cId, EndDate = contractIdToEndDate.get(cId))
        );
      }
      try {
        Database.update(cons, true, AccessLevel.SYSTEM_MODE);
      } catch (Exception ex) {
        Crt_Helper_LogManager.pushError(
          ex,
          Crt_ContractVersion_ServiceHelper.CLASS_NAME,
          null
        );
      }
    }
  }

  /**
   * @description When Contract Journey sets CRT_UpdatedFromContractJourney__c and clears core CV fields
   * on Signed/Active records, restore those fields from the prior trigger state so validation and UI stay consistent.
   * @param newList Contract versions being updated
   * @param oldMap Prior versions by Id
   */
  public static void restoreCvCoreFieldsClearedByContractJourney(
    List<vlocity_cmt__ContractVersion__c> newList,
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap
  ) {
    if (newList == null || newList.isEmpty() || oldMap == null) {
      return;
    }
    for (vlocity_cmt__ContractVersion__c cvNew : newList) {
      if (cvNew.Id == null) {
        continue;
      }
      vlocity_cmt__ContractVersion__c cvOld = oldMap.get(cvNew.Id);
      if (cvOld == null || cvNew.CRT_UpdatedFromContractJourney__c != true) {
        continue;
      }
      Boolean isSignedOrActive =
        cvNew.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_SIGNED ||
        cvNew.vlocity_cmt__Status__c ==
        Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE;
      if (!isSignedOrActive) {
        continue;
      }
      if (
        cvNew.Crt_Effective_Start_Date__c == null &&
        cvOld.Crt_Effective_Start_Date__c != null
      ) {
        cvNew.Crt_Effective_Start_Date__c = cvOld.Crt_Effective_Start_Date__c;
      }
      if (
        String.isBlank(cvNew.Crt_Signature_Type__c) &&
        String.isNotBlank(cvOld.Crt_Signature_Type__c)
      ) {
        cvNew.Crt_Signature_Type__c = cvOld.Crt_Signature_Type__c;
      }
      if (
        String.isBlank(cvNew.Crt_Document_Source__c) &&
        String.isNotBlank(cvOld.Crt_Document_Source__c)
      ) {
        cvNew.Crt_Document_Source__c = cvOld.Crt_Document_Source__c;
      }
    }
  }

  @testVisible
  private static List<vlocity_cmt__ContractVersion__c> filterContractVersions(
    List<vlocity_cmt__ContractVersion__c> newList,
    Map<Id, vlocity_cmt__ContractVersion__c> oldMap
  ) {
    List<vlocity_cmt__ContractVersion__c> result = new List<vlocity_cmt__ContractVersion__c>();

    for (vlocity_cmt__ContractVersion__c version : newList) {
      vlocity_cmt__ContractVersion__c oldVersion = oldMap.get(version.Id);

      String newStatus = version.vlocity_cmt__Status__c;
      String oldStatus = oldVersion != null
        ? oldVersion.vlocity_cmt__Status__c
        : null;

      Boolean statusChangedToSigned =
        oldStatus != Crt_ContractVersion_ServiceHelper.STATUS_SIGNED &&
        newStatus == Crt_ContractVersion_ServiceHelper.STATUS_SIGNED;
      Boolean statusChangedToActive =
        oldStatus != Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE &&
        newStatus == Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE;
      Boolean isSignedOrActive =
        newStatus == Crt_ContractVersion_ServiceHelper.STATUS_SIGNED ||
        newStatus == Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE;
      Boolean startChanged =
        oldVersion != null &&
        oldVersion.Crt_Effective_Start_Date__c !=
        version.Crt_Effective_Start_Date__c;

      if (
        statusChangedToSigned ||
        statusChangedToActive ||
        (isSignedOrActive && startChanged)
      ) {
        result.add(version);
      }
    }

    return result;
  }

  @testVisible
  private static void processSignedContracts(
    List<vlocity_cmt__ContractVersion__c> versions,
    Map<Id, Contract> contractMap
  ) {
    Set<Id> clientIds = new Set<Id>();
    Set<Id> agencyIds = new Set<Id>();

    for (Contract c : contractMap.values()) {
      clientIds.add(c.AccountId);
      agencyIds.add(c.vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c);
    }

    List<Crt_Account_Relationship__c> existing = Crt_ContractVersion_ServiceHelper.fetchAccountRelationships(
      clientIds,
      agencyIds
    );

    List<Crt_Account_Relationship__c> toInsert = new List<Crt_Account_Relationship__c>();
    Map<Id, Crt_Account_Relationship__c> toUpdateMap = new Map<Id, Crt_Account_Relationship__c>();
    List<Contract> contractsToUpdate = new List<Contract>();

    for (vlocity_cmt__ContractVersion__c version : versions) {
      Contract contract = contractMap.get(version.vlocity_cmt__ContractId__c);
      if (contract == null) {
        continue;
      }

      handleContractStartDate(version, contract, contractsToUpdate);
      handleSignedRelationship(
        version,
        contract,
        existing,
        toInsert,
        toUpdateMap
      );
    }

    performDml(toInsert, toUpdateMap, contractsToUpdate);
  }

  @testVisible
  private static void handleContractStartDate(
    vlocity_cmt__ContractVersion__c version,
    Contract contract,
    List<Contract> contractsToUpdate
  ) {
    Boolean isSignedOrActive =
      version.vlocity_cmt__Status__c ==
      Crt_ContractVersion_ServiceHelper.STATUS_SIGNED ||
      version.vlocity_cmt__Status__c ==
      Crt_ContractVersion_ServiceHelper.STATUS_ACTIVE;

    if (!isSignedOrActive) {
      return;
    }

    if (
      contract.StartDate != null &&
      version.Crt_Effective_Start_Date__c >= contract.StartDate
    ) {
      return;
    }

    if (
      version.Crt_CVSubType__c ==
      Crt_ContractVersion_ServiceHelper.INITIAL_CONTRACT &&
      version.vlocity_cmt__Type__c ==
      Crt_ContractVersion_ServiceHelper.CV_TYPE_INITIAL
    ) {
      return;
    }

    contract.StartDate = version.Crt_Effective_Start_Date__c;
    contractsToUpdate.add(contract);
  }

  @testVisible
  private static void handleSignedRelationship(
    vlocity_cmt__ContractVersion__c version,
    Contract contract,
    List<Crt_Account_Relationship__c> existing,
    List<Crt_Account_Relationship__c> toInsert,
    Map<Id, Crt_Account_Relationship__c> toUpdateMap
  ) {
    if (
      version.vlocity_cmt__Status__c !=
      Crt_ContractVersion_ServiceHelper.STATUS_SIGNED
    ) {
      return;
    }

    if (
      contract.Crt_whoispayor__c !=
      Crt_ContractVersion_ServiceHelper.CONTRACTED_AGENCY
    ) {
      return;
    }

    Id clientId = contract.AccountId;
    Id agencyId = contract.vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c;

    if (
      Crt_ContractVersion_ServiceHelper.hasSameContractualAgency(
        existing,
        clientId,
        agencyId
      )
    ) {
      return;
    }

    if (!version.Crt_Hybrid_Account__c) {
      Crt_Account_Relationship__c rel = Crt_ContractVersion_ServiceHelper.fetchExistingClientRelation(
        existing,
        clientId
      );

      if (rel != null) {
        rel.Crt_End_Date__c = version.Crt_Effective_Start_Date__c;
      }

      if (rel != null && rel.Id != null) {
        toUpdateMap.put(rel.Id, rel);
      }
    }

    toInsert.add(
      Crt_ContractVersion_ServiceHelper.createNewRelationship(
        clientId,
        agencyId,
        version.Crt_Effective_Start_Date__c
      )
    );
  }

  private static void performDml(
    List<Crt_Account_Relationship__c> toInsert,
    Map<Id, Crt_Account_Relationship__c> toUpdateMap,
    List<Contract> contractsToUpdate
  ) {
    if (!toInsert.isEmpty()) {
      Database.insert(toInsert, true, AccessLevel.SYSTEM_MODE);
    }

    if (!toUpdateMap.isEmpty()) {
      Database.update(toUpdateMap.values(), true, AccessLevel.SYSTEM_MODE);
    }

    if (!contractsToUpdate.isEmpty()) {
      Database.update(contractsToUpdate, true, AccessLevel.SYSTEM_MODE);
    }
  }

  public static void autoSubmitCGrowthOrders(List<vlocity_cmt__ContractVersion__c> newList, Map<Id, vlocity_cmt__ContractVersion__c> oldMap) {
    if (newList == null || newList.isEmpty()) {
      return;
    }

    Id cvCGrowthRecordTypeId = Schema.SObjectType.vlocity_cmt__ContractVersion__c
      .getRecordTypeInfosByDeveloperName()
      .get(Crt_ContractVersion_ServiceHelper.CRT_RT_CV_OPERATIONAL_CGROWTH)
      .getRecordTypeId();

    Set<Id> eligibleCvIds = new Set<Id>();
    for (vlocity_cmt__ContractVersion__c cvNew : newList) {
      vlocity_cmt__ContractVersion__c cvOld = oldMap != null
        ? oldMap.get(cvNew.Id)
        : null;

      if (isEligibleForCGrowthOrderAutoSubmit(cvNew, cvOld, cvCGrowthRecordTypeId)) {
        eligibleCvIds.add(cvNew.Id);
      }
    }

    if (eligibleCvIds.isEmpty()) {
      return;
    }

    if (Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
      return;
    }

    List<String> orderIds = new List<String>();
    for (Order o : [
      SELECT Id, Crt_Integration_Request_Information__c
      FROM Order
      WHERE
        Crt_Contract_Version__c IN :eligibleCvIds
        AND Status = 'Draft'
        AND Technical_operation_team__c != null
      WITH SECURITY_ENFORCED
    ]) {
      if (String.isNotBlank(o.Crt_Integration_Request_Information__c)) {
        orderIds.add(String.valueOf(o.Id));
      }
    }

    if (orderIds.isEmpty()) {
      return;
    }

    System.enqueueJob(new Crt_Helper_OrderAutoSubmitQueueable(orderIds));
  }

  private static Boolean isEligibleForCGrowthOrderAutoSubmit(
    vlocity_cmt__ContractVersion__c cvNew,
    vlocity_cmt__ContractVersion__c cvOld,
    Id cvCGrowthRecordTypeId
  ) {
    if (
      cvNew == null ||
      cvNew.Id == null ||
      cvOld == null ||
      cvCGrowthRecordTypeId == null
    ) {
      return false;
    }

    Boolean isCGrowth = cvNew.RecordTypeId == cvCGrowthRecordTypeId;

    if (!isCGrowth) {
      return false;
    }

    Boolean isSigned =
      cvNew.vlocity_cmt__Status__c ==
      Crt_ContractVersion_ServiceHelper.STATUS_SIGNED;

    Boolean isNotPostSignaturePending =
      cvNew.Crt_Sales_Admin_Review__c !=
      Crt_ContractVersion_ServiceHelper.SALES_ADMIN_REVIEW_POST_SIGNATURE_PENDING;


    Boolean isTransitionToFullyApproved =
      cvOld.vlocity_cmt__Status__c !=
      Crt_ContractVersion_ServiceHelper.STATUS_SIGNED ||
      cvOld.Crt_Sales_Admin_Review__c ==
      Crt_ContractVersion_ServiceHelper.SALES_ADMIN_REVIEW_POST_SIGNATURE_PENDING;

    return isSigned && isNotPostSignaturePending && isTransitionToFullyApproved;
  }
}