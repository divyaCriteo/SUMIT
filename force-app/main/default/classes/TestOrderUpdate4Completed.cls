public class TestOrderUpdate4Completed {
    public static void updateOrd(){
        // 1. Fetch Completed orders with no cumulative amount yet
        List<Order> newOrderList = [
            SELECT Id,
                   Crt_Adjusted_Amount__c,
                   Crt_Current_Cumulative_Amount__c,
                   TotalAmount,
                   Crt_TECH_Reference_Number__c
            FROM Order
            WHERE Status = 'Completed'
              AND Crt_Current_Cumulative_Amount__c = NULL
              AND Crt_TECH_Reference_Number__c != NULL
        ];
        
        // Map to store Order Id → Tech Reference Number
        Map<Id, String> newOrderMap = new Map<Id, String>();
        Set<String> techRefSet = new Set<String>();
        
        for (Order ord : newOrderList) {
            newOrderMap.put(ord.Id, ord.Crt_TECH_Reference_Number__c);
            techRefSet.add(ord.Crt_TECH_Reference_Number__c);
        }
        
        // 2. Aggregate query on previously completed orders
        Map<String, Decimal> oldOrderMap = new Map<String, Decimal>();
        
        if (!techRefSet.isEmpty()) {
            List<AggregateResult> aggResults = [
                SELECT Crt_TECH_Reference_Number__c techRef,
                       SUM(TotalAmount) totalAmount
                FROM Order
                WHERE Status = 'Completed'
                  AND Crt_Current_Cumulative_Amount__c != NULL
                  AND Crt_TECH_Reference_Number__c IN :techRefSet
                  AND Id NOT IN :newOrderMap.keySet()
                GROUP BY Crt_TECH_Reference_Number__c
                HAVING SUM(TotalAmount) > 0
            ];
        
            for (AggregateResult ar : aggResults) {
                oldOrderMap.put(
                    (String) ar.get('techRef'),
                    (Decimal) ar.get('totalAmount')
                );
            }
        }
        
        // 3. Update cumulative amount on new orders
        for (Order ord : newOrderList) {
            ord.Crt_Current_Cumulative_Amount__c =
                oldOrderMap.containsKey(ord.Crt_TECH_Reference_Number__c)
                ? oldOrderMap.get(ord.Crt_TECH_Reference_Number__c)
                : 0;
        }
        
        // 4. DML update
        if (!newOrderList.isEmpty()) {
            update newOrderList;
        }

    }
}