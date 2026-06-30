global class CRT_UpdateOrderNameBatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT Id, OrderNumber, Account.Name FROM Order WHERE AccountId != null'
        );
    }

    global void execute(Database.BatchableContext bc, List<Order> scope) {
        for (Order o : scope) {
            o.Name = ('Order - ' + o.Account.Name + ' - ' + o.OrderNumber).substring(0, Math.min(80,('Order - ' + o.Account.Name + ' - ' + o.OrderNumber).length()));
        }

        Database.SaveResult[] results = Database.update(scope, false);

        Integer failedCount = 0;
        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                failedCount++;
            }
        }

        System.debug('❌ Batch chunk failed records: ' + failedCount);

        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                for (Database.Error err : results[i].getErrors()) {
                    System.debug(
                        'Order Id: ' + scope[i].Id +
                        ' | Error: ' + err.getMessage()
                    );
                }
            }
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('✅ UpdateOrderNameBatch finished');
    }
}