import {getDataHandler} from "vlocity_cmt/utility";
import {logError} from 'c/commonLoggingUtils'

export async function callCriteoBillingEntityMatrix(
	payorCountryGroup,
	oACountryGroup,
	contractRecordType
) {
	try {
		let inputMap = {
			PayorCountryGroup: payorCountryGroup,
			OACountryGroup: oACountryGroup,
			ContractRecordType: contractRecordType
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_CriteoBillingEntity",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callAccountsPayablePaymentTermsMatrix(contractRecordType, region) {
	try {
		let inputMap = {
			ContractRecordType: contractRecordType,
			Region: region
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_AccountsPayablePaymentTerms",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callAccountsReceivablePaymentTermsMatrix(
	contractRecordType,
	creditSegment,
	billOption,
	region,
	paymentMethod
) {
	try {
		let inputMap = {
			ContractRecordType: contractRecordType,
			CreditSegment: creditSegment,
			BillOption: billOption,
			Region: region,
			PaymentMethod: paymentMethod
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_AccountsReceivablePaymentTerms",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callBillingCurrencyMatrix(contractRecordType, criteoBillingEntity) {
	try {
		let inputMap = {
			ContractRecordType: contractRecordType,
			CriteoBillingEntity: criteoBillingEntity
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_BillingCurrency",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callOtherFinanceTermsMatrix(contractRecordType, payorRegion, termType) {
	try {
		let inputMap = {
			ContractRecordType: contractRecordType,
			PayorRegion: payorRegion,
			TermType: termType
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_OtherFinanceTerms",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callPaymentMethodMatrix(
	payorSEPA,
	contractRecordType,
	criteoBillingEntity,
	billingCurrency,
	creditSegment,
	billOption,
	selfRegistration
) {
	try {
		let inputMap = {
			PayorSEPA: payorSEPA,
			ContractRecordType: contractRecordType,
			CriteoBillingEntity: criteoBillingEntity,
			BillingCurrency: billingCurrency,
			CreditSegment: creditSegment,
			BillOption: billOption,
			SelfRegistration: selfRegistration
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_PaymentMethod",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callLegalTermsMatrix(termType, contractRecordType, payorRegion) {
	try {
		let inputMap = {
			ContractRecordType: contractRecordType,
			PayorRegion: payorRegion,
			TermType: termType
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_LegalTerms",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}

export async function callNumericLegalTermsMatrix(termType, contractRecordType, payorRegion) {
	try {
		let inputMap = {
			ContractRecordType: contractRecordType,
			PayorRegion: payorRegion,
			TermType: termType
		};

		let datasourcedef = JSON.stringify({
			type: "integrationprocedure",
			value: {
				ipMethod: "CRT_NumericLegalTerms",
				inputMap: JSON.stringify(inputMap)
			}
		});

		let data = await getDataHandler(datasourcedef);
		let response = JSON.parse(data).IPResult[0];
		return response;
	}
	catch (error) {
		logError("Failed to retrieve matrix data " + JSON.stringify(error));
	}
	return null;
}