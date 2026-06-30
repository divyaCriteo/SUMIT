public class TestOrderUpdate {
    public static void updateOrder(){
        // 1. Fetch In Progress orders
        List<Order> newOrderList = [
            SELECT Id,
                   Crt_Adjusted_Amount__c,
                   Crt_Current_Cumulative_Amount__c,
                   TotalAmount,
                   Crt_TECH_Reference_Number__c
            FROM Order
            WHERE Status = 'In Progress'
                  AND Crt_TECH_Reference_Number__c != NULL
        ];
        
        // Map to store Order Id → Tech Reference Number
        Map<Id, String> newOrderMap = new Map<Id, String>();
        Set<String> techRefSet = new Set<String>();
        
        for (Order ord : newOrderList) {
            newOrderMap.put(ord.Id, ord.Crt_TECH_Reference_Number__c);
            techRefSet.add(ord.Crt_TECH_Reference_Number__c);
        }
        
        // 2. Aggregate query on Completed orders
        List<AggregateResult> aggResults = [
            SELECT Crt_TECH_Reference_Number__c techRef,
                   SUM(TotalAmount) totalAmount
            FROM Order
            WHERE Crt_TECH_Reference_Number__c IN :techRefSet
                  AND Status = 'Completed'
            GROUP BY Crt_TECH_Reference_Number__c
            HAVING SUM(TotalAmount) > 0
        ];
        
        // Map Tech Reference → Sum(TotalAmount)
        Map<String, Decimal> oldOrderMap = new Map<String, Decimal>();
        for (AggregateResult ar : aggResults) {
            oldOrderMap.put(
                (String) ar.get('techRef'),
                (Decimal) ar.get('totalAmount')
            );
        }
        
        // 3. Update cumulative amount on new orders
        for (Order ord : newOrderList) {
            if (oldOrderMap.containsKey(ord.Crt_TECH_Reference_Number__c)) {
                ord.Crt_Current_Cumulative_Amount__c =
                    oldOrderMap.get(ord.Crt_TECH_Reference_Number__c);
            } else {
                ord.Crt_Current_Cumulative_Amount__c = 0;
            }
        }
        
        // 4. DML update
        if (!newOrderList.isEmpty()) {
            update newOrderList;
        }

    }
}