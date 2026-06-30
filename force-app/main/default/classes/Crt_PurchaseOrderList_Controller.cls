/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_PurchaseOrderList_Controller
 * Author          : Kalyani (LTIM)
 * Created Date    : May 6, 2026
 * Last Modified By: Kalyani (LTIM)
 * Last Modified On: May 6, 2026
 * Description     : This class implements for fetching the list of Purchase Order records based on Client Legal Entity also other functionality of PO for lwc crtPurchaseorderlist.
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  May 6, 2026  │ Kalyani (LTIM)   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public without sharing class Crt_PurchaseOrderList_Controller {

	@AuraEnabled(cacheable=true)
	public static List<Crt_Purchase_Order__c>  getPurchaseOrderDetails(Id recordId) {
		 return [SELECT Id,
		                Name,
		                Crt_PONumber__c, 
						Crt_AccountId__c,
						Crt_AccountId__r.Name,
						Crt_ClientLegalEntity__c,
						Crt_ClientLegalEntity__r.Name, 
						Crt_POLevel__c, 
						Crt_POScope__c, 
						Crt_StartDate__c, 
						Crt_EndDate__c
		        FROM Crt_Purchase_Order__c
				WHERE Crt_AccountId__c = :recordId];
    
	}

	@AuraEnabled
	public static void deletePurchaseOrder(Id poId) {

		if (poId == null) {
			throw new AuraHandledException('Purchase Order Id is required.');
		}

		try {

			 delete new Crt_Purchase_Order__c(Id = poId);

        } catch (Exception e) {
            throw new AuraHandledException(
				'Error deleting Purchase Order: ' + e.getMessage()
			);
		}
	}



	

//here
		@AuraEnabled(cacheable=true)
		public static List<ServiceAccountOption> getServiceAccountsForPO(Id recordId) {
			Map<Id, ServiceAccountOption> uniqueServiceAccounts = new Map<Id, ServiceAccountOption>();

			for (vlocity_cmt__Subscription__c sub : [
				SELECT Id,
					vlocity_cmt__Status__c,
					Crt_Service_Account__c,
					Crt_Service_Account__r.Name,
					Crt_PlatformId__c
				FROM vlocity_cmt__Subscription__c
				WHERE Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c = :recordId
				AND vlocity_cmt__Status__c != 'Cancelled'
				AND Crt_Service_Account__c != null
			]) {
				if (!uniqueServiceAccounts.containsKey(sub.Crt_Service_Account__c)) {
					uniqueServiceAccounts.put(
						sub.Crt_Service_Account__c,
						new ServiceAccountOption(
							String.valueOf(sub.Crt_Service_Account__c),
							sub.Crt_Service_Account__r.Name,
							sub.Crt_PlatformId__c
						)
					);
				}
			}

			return uniqueServiceAccounts.values();
		}

		@AuraEnabled(cacheable=true)
		public static List<CountryOption> getCountriesForPO(Id recordId) {
			Map<String, CountryOption> uniqueCountries = new Map<String, CountryOption>();

			for (vlocity_cmt__Subscription__c sub : [
				SELECT Id,
					vlocity_cmt__Status__c,
					Crt_Service_Account__c,
					Crt_Service_Account__r.BillingCountry
				FROM vlocity_cmt__Subscription__c
				WHERE Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c = :recordId
				AND vlocity_cmt__Status__c != 'Cancelled'
				AND Crt_Service_Account__c != null
				AND Crt_Service_Account__r.BillingCountry != null
			]) {
				String country = sub.Crt_Service_Account__r.BillingCountry;

				if (!uniqueCountries.containsKey(country)) {
					uniqueCountries.put(
						country,
						new CountryOption(country, country)
					);
				}
			}

			return uniqueCountries.values();
		}

		public class ServiceAccountOption {
			@AuraEnabled public String id;
			@AuraEnabled public String serviceAccountName;
			@AuraEnabled public String platformId;

			public ServiceAccountOption(String id, String serviceAccountName, String platformId) {
				this.id = id;
				this.serviceAccountName = serviceAccountName;
				this.platformId = platformId;
			}
		}

		public class CountryOption {
			@AuraEnabled public String id;
			@AuraEnabled public String country;

			public CountryOption(String id, String country) {
				this.id = id;
				this.country = country;
			}
		}



		// Ticket:28593

		@AuraEnabled(cacheable=true)
		public static List<ClientOption> getClientsForAgencyPO(Id recordId) {
			Map<Id, ClientOption> uniqueClients = new Map<Id, ClientOption>();

			for (vlocity_cmt__Subscription__c sub : [
				SELECT Id,
					Crt_Contracted_Agency__c,
					Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
					Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Name,
					Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c
				FROM vlocity_cmt__Subscription__c
				WHERE Crt_Contracted_Agency__c = :recordId
				AND vlocity_cmt__Status__c != 'Cancelled'
				AND Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c = 'Contracted Agency'
				AND Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c != null
			]) {
				Id clientId = sub.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;
				String clientName = sub.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Name;

				if (!uniqueClients.containsKey(clientId)) {
					uniqueClients.put(
						clientId,
						new ClientOption(
							String.valueOf(clientId),
							clientName
						)
					);
				}
			}

			return uniqueClients.values();
		}

		public class ClientOption {
			@AuraEnabled public String value;
			@AuraEnabled public String label;

			public ClientOption(String value, String label) {
				this.value = value;
				this.label = label;
			}
		}



		@AuraEnabled(cacheable=true)
		public static List<ServiceAccountOption> getServiceAccountsForAgencyPO(Id recordId) {
			Map<Id, ServiceAccountOption> uniqueServiceAccounts = new Map<Id, ServiceAccountOption>();

			for (vlocity_cmt__Subscription__c sub : [
				SELECT Id,
					vlocity_cmt__Status__c,
					Crt_Contracted_Agency__c,
					Crt_Service_Account__c,
					Crt_Service_Account__r.Name,
					Crt_PlatformId__c,
					Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c
				FROM vlocity_cmt__Subscription__c
				WHERE Crt_Contracted_Agency__c = :recordId
				AND vlocity_cmt__Status__c != 'Cancelled'
				AND Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c = 'Contracted Agency'
				AND Crt_Service_Account__c != null
			]) {
				if (!uniqueServiceAccounts.containsKey(sub.Crt_Service_Account__c)) {
					uniqueServiceAccounts.put(
						sub.Crt_Service_Account__c,
						new ServiceAccountOption(
							String.valueOf(sub.Crt_Service_Account__c),
							sub.Crt_Service_Account__r.Name,
							sub.Crt_PlatformId__c
						)
					);
				}
			}

			return uniqueServiceAccounts.values();
		}


	@AuraEnabled(cacheable=true)
	public static List<CountryOption> getCountriesForAgencyPO(Id recordId) {
		Map<String, CountryOption> uniqueCountries = new Map<String, CountryOption>();

		for (vlocity_cmt__Subscription__c sub : [
			SELECT Id,
				vlocity_cmt__Status__c,
				Crt_Contracted_Agency__c,
				Crt_Service_Account__c,
				Crt_Service_Account__r.BillingCountry,
				Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c
			FROM vlocity_cmt__Subscription__c
			WHERE Crt_Contracted_Agency__c = :recordId
			AND vlocity_cmt__Status__c != 'Cancelled'
			AND Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c = 'Contracted Agency'
			AND Crt_Service_Account__c != null
			AND Crt_Service_Account__r.BillingCountry != null
		]) {
			String country = sub.Crt_Service_Account__r.BillingCountry;

			if (!uniqueCountries.containsKey(country)) {
				uniqueCountries.put(
					country,
					new CountryOption(country, country)
				);
			}
		}

		return uniqueCountries.values();
	}

}