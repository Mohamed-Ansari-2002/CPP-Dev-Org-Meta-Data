public class FutureMethodCalloutTriggerHandler {
    
    @future(callout = true)
    public static void sendAccountToExternalSystem(Set<Id> accountIds){
        
        List<Account> accountList = [SELECT Id, Name, Industry FROM Account WHERE Id IN :accountIds];
        
        for(Account account : accountList){
            try {
                HttpRequest req = new HttpRequest();
                req.setEndpoint('https://api.external-system.com/accounts');
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                
                // prepare JSON
                String body = JSON.serialize(new Map<String, Object>{
                    'accountId' => account.Id,
                    'name'      => account.Name,
                    'industry'  => account.Industry
                });
                req.setBody(body);
                
                Http http = new Http();
                HttpResponse res = http.send(req);
                
                System.debug('Response: ' + res.getBody());
            } catch (Exception e) {
                System.debug('Error: ' + e.getMessage());
            } 
        }
    }
}