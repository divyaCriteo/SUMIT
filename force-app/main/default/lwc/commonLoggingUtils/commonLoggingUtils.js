import debug from '@salesforce/apex/Crt_Helper_LogManager.debug';
import error from '@salesforce/apex/Crt_Helper_LogManager.error';
import info from '@salesforce/apex/Crt_Helper_LogManager.info';
import critical from '@salesforce/apex/Crt_Helper_LogManager.critical';

/**
 * 
 *  Import this LWC so that you'll be able to log from LWC
 * 
 *  add the import: import {logError} from 'c/commonLoggingUtils'
 * 
 *  Then just simply log: logError('My Error message','TheNameOfMyComponent','Record_Id_We_Are_Working_On');
 * 
 */
async function logInfo(message , lwcComponentName , recordId) {
    await info({
        message: message,
        componentWhereErrorOccured: lwcComponentName,
        linkedEntityId: recordId
    });
}

async function logDebug(message , lwcComponentName , recordId) {
    await debug({
        message: message,
        componentWhereErrorOccured: lwcComponentName,
        linkedEntityId: recordId
    });
}


async function logError(errorMessage , lwcComponentName , recordId) {
    await error({
        error: errorMessage,
        componentWhereErrorOccured: lwcComponentName,
        linkedEntityId: recordId
    });
}

async function logCritical(errorMessage , lwcComponentName , recordId) {
    await critical({
        error: errorMessage,
        componentWhereErrorOccured: lwcComponentName,
        linkedEntityId: recordId
    });
}

export { logInfo, logDebug, logError, logCritical };