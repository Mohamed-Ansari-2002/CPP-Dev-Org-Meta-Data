public class AggregateResultDemo {
    
    public static void method1(){
        List<AggregateResult> results = [SELECT AccountId, Count(Id) total_contacts
                                         FROM Contact
                                         GROUP BY AccountId];
        
        for(AggregateResult ar : results){
            Id accountId = (Id) ar.get('AccountId');
            Integer contactCount = (Integer) ar.get('total_contacts');
            
            System.debug('Account Id: ' + accountId + ' Total Contacts: ' + contactCount);
        }
    }
    
    public static void method2(){
        List<AggregateResult> results = [SELECT AccountId, Count(Id) total_count, MIN(Amount) min_amount, MAX(Amount) max_amount, SUM(Amount) sum_amount
                                         FROM Opportunity
                                         GROUP BY AccountId];
        
        for(AggregateResult ar : results){
            Id accountId = (Id) ar.get('AccountId');
            Integer oppCount = (Integer) ar.get('total_count');
            Decimal minAmount = (Decimal) ar.get('min_amount');
            Decimal maxAmount = (Decimal) ar.get('max_amount');
            Decimal sumAmount = (Decimal) ar.get('sum_amount');
            
            System.debug(
                'Account Id: ' + accountId +
                ' | Opportunity Count: ' + oppCount +
                ' | Min Amount: ' + minAmount +
                ' | Max Amount: ' + maxAmount +
                ' | Sum Amount: ' + sumAmount
            );
        }
    }
}