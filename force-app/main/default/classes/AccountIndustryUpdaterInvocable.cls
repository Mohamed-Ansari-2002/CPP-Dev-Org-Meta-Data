//Business need: Admins want a way to bulk update Accounts’ Industry field using Flow, without writing SOQL/DML inside the Flow.
public with sharing class AccountIndustryUpdaterInvocable {

    public class Request{
        @InvocableVariable(required = true label = 'Account Id')
        public Id accountId;
        
        @InvocableVariable(required = true label = 'New Industry')
        public String newIndustry;
    }
    
    public class Response{
        @InvocableVariable(label = 'Result Message')
        public String message;
    }
    
    @InvocableMethod(label='Update Account Industry' description='Updates Industry field on given Accounts')
    public static List<Response> updateIndustry(List<Request> requests){
        List<Response> results = new List<Response>();
        List<Account> accountsToUpdate = new List<Account>();
        
        for(Request request : requests){
            if(request.accountId != null && String.isNotBlank(request.newIndustry)){
                accountsToUpdate.add(new Account(Id = request.accountId, Industry = request.newIndustry));
            }
        }
        
        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
        
        for(Account account : accountsToUpdate){
            Response response = new Response();
            response.message = 'Account Updated : ' + account.Id + ' To Industry: ' + account.industry;
            results.add(response);
        }
        return results;
    }
}