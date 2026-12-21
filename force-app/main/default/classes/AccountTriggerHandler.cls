public class AccountTriggerHandler {
    
    //Throughout the transaction the static variable will be same.
    public static Boolean isUpdated = false;
    
    //Approach - 1 (Recommended Approach)
    public static void updateMessageApproach1(List<Account> accList, String message){
        for(Account account : accList){
            account.Message__c = message;
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Approach - 2 - //Problem with After update event.
    public static void updateMessageApproach2(List<Account> accountList, String message){
        List<Account> accountNewList = new List<Account>();	//Trigger.new is can modify Only in Before Event Not In After Event.
        
        for(Account account : accountList){
            Account accountNew = new Account(Id = account.Id);
            accountNew.Message__c = message;
            accountNewList.add(accountNew);
        }
        
        try{
            update accountNewList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Approach - 3 - Problem with After update event.
    public static void updateMessageApproach3(List<Account> accountList, String message){
        Set<Id> accIdSet = new Set<Id>();
        for(Account account : accountList){
            accIdSet.add(account.Id);
        }
        
        List<Account> newAccList = [SELECT Id
                                    FROM Account
                                    WHERE Id IN :accIdSet];
        
        for(Account newAcc : newAccList){
            newAcc.Message__c = message;
        }
        
        update newAccList;
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Recursive Example - issue is fixed with static variable: (If we using from external system go with this approach)
    public static void updateMessageApproach4(Map<Id, Account> newMap, String message){
        if(isUpdated == false){
            List<Account> newAccountList = [SELECT Id
                                            FROM Account
                                            WHERE Id IN :newMap.keySet()];
            
            for(Account newAccount : newAccountList){
                newAccount.Message__c = message; //Assume this is coming from an external system.
            }
            isUpdated = true;
            update newAccountList;
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    public static void createFollower(List<Account> accList){
        List<EntitySubscription> accEntitySubList = new List<EntitySubscription>();
        
        for(Account account : accList){
            EntitySubscription accEntitySub = new EntitySubscription();
            accEntitySub.SubscriberId = account.PoC__c;
            accEntitySub.ParentId = account.Id;
            accEntitySubList.add(accEntitySub);
        }
        
        if(accEntitySubList.size() > 0){
            insert accEntitySubList;
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    public static void employeeCountByRating(List<Account> accountList){
        List<Account> listOfAccounts = new List<Account>();
        for(Account account : accountList){
            if(account.NumberOfEmployees > 500){
                account.Rating = 'Cold';
            }
            if(account.NumberOfEmployees > 1000){
                account.Rating = 'Warm';
            }
            if(account.NumberOfEmployees > 5000){
                account.Rating = 'Hot';
            }
            listOfAccounts.add(account);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    public static void shareAccountWithPOC(List<Account> accountList){
        List<AccountShare> accountShareList = new List<AccountShare>();
        
        for(Account account : accountList){
            //Create an instance of AccountShare
            AccountShare accountShare = new AccountShare();
            
            //Populate the fields
            accountShare.AccountId = account.Id;
            accountShare.UserOrGroupId = account.PoC__c;
            accountShare.AccountAccessLevel = 'Read';
            accountShare.OpportunityAccessLevel = 'Read';
            accountShare.CaseAccessLevel = 'Read';
            
            //Add the accountShare to the List 'accountShareList'
            accountShareList.add(accountShare);
        }
        
        if(!accountShareList.isEmpty()){
            insert accountShareList;
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //If an Account has more than 5 Contacts → don’t allow deletion (using before delete).
    public static void preventDeletion(List<Account> accountList){
        
        Set<Id> accountIds = new Set<Id>();
        for(Account accountId : accountList){
            accountIds.add(accountId.Id);
        }
        
        List<AggregateResult> exisitingContacts = [SELECT AccountId, Count(Id) contact_count
                                                   FROM Contact
                                                   WHERE AccountId IN :accountIds
                                                   GROUP BY AccountId];
        
        Map<Id, Integer> accountIdContactMap = new  Map<Id, Integer>();
        for(AggregateResult arr : exisitingContacts){
            accountIdContactMap.put((Id)arr.get('AccountId'), (Integer)arr.get('contact_count'));
        }
        
        for(Account account : accountList){
            if(accountIdContactMap.get(account.Id) >= 5){
                account.addError('You cannot delete this Account because it has more than 5 Contacts.');
            }
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //If an Account is deleted → create a “Deletion Log” record (using after delete).
    public static void afterDeletionLog(List<Account> accountList){
        
        List<Account_Deletion_Log__c> logs = new List<Account_Deletion_Log__c>();
        
        for(Account account : accountList){
            Account_Deletion_Log__c log = new Account_Deletion_Log__c();
            log.Name = account.Name;
            log.Record_Id__c = account.Id;
            log.Deleted_By__c = UserInfo.getUserId();
            log.Deleted_On__c = System.now();
            
            logs.add(log);
        }
        
        try{
            insert logs;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Prevent duplicate record creation (Name) Field...
    public static void validationForDuplicateNameInAccount(List<Account> accountList){
        List<Account> existingAccountList = [SELECT Name
                                             FROM Account];
        
        Set<String> accountNames = new Set<String>();
        
        for(Account accName : existingAccountList){
            accountNames.add(accName.Name);
        }
        
        for(Account acc : accountList){
            if(accountNames.contains(acc.name)){
                acc.addError('Account name should be unique');
            }   
        }        
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //In a account the status field gets updated means related contact status field also should update.
    public static void accountUpdateRelatedContact(List<Account> accountList, Map<Id, Account> oldMap){
        
        Set<Id> accountIds = new Set<Id>();
        
        //add the account Id only when the status field is updated.
        for(Account account : accountList){
            Account oldRecord = oldMap.get(account.Id);
            if(account.Status__c != oldRecord.Status__c){
                accountIds.add(account.Id);
            }
        }
        
        if(accountIds.isEmpty()){
            return;
        }
        
        //Query the related contacts
        List<Contact> relatedContacts = [SELECT Id, Status__c, AccountId
                                         FROM Contact
                                         WHERE AccountId IN :accountIds];
        
        //Map for New Values
        Map<Id, Account> accountMap = new Map<Id, Account>(accountList);	//accountList => New Value
        
        for(Contact contact : relatedContacts){
            contact.Status__c = accountMap.get(contact.AccountId).Status__c;
        }
        
        if(!relatedContacts.isEmpty()){
            update relatedContacts;
        }
    }
    
    //===========================================================================================================================================
    
    //Prevent a record creation for particular profile users.
    public static void preventRecordCreation(List<Account> accountList){
        
        Id currentProfileId = UserInfo.getProfileId();
        String restrictedProfileName = 'Custom: Sales Profile';
        
        String currentProfileName = [SELECT Name
                                     FROM Profile
                                     WHERE Id = :currentProfileId].Name;
        
        
        if(restrictedProfileName == currentProfileName){
            for(Account account : accountList){
                account.addError('Sales Profile users not suppose to create a record!!!');
            }
        }
    }
    
    //===========================================================================================================================================
    
    //Prevent a record deletion for particular profile users.
    public static void preventRecordDeletion(List<Account> oldAccountList){
        
        Id currentProfileId = UserInfo.getProfileId();
        String restrictedProfileName = 'Custom: Sales Profile';
        
        String currentProfileName = [SELECT Name
                                     FROM Profile
                                     WHERE Id =: currentProfileId].Name;
        
        for(Account account : oldAccountList){
            account.addError('Sales Profile users not suppose to delete a record!!!');
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //In Account => POC => User To Add on Queue.
    public static void addAccountPocToQueue(List<Account> newAccountList){
        
        Group queue = [SELECT Name
                       FROM Group
                       WHERE Type = 'Queue' AND Name = 'Account POC Queue' LIMIT 1];
        
        Set<Id> userIdsFromPoc = new Set<Id>();
        
        for(Account account : newAccountList){
            if(account.PoC__c != null){
                userIdsFromPoc.add(account.PoC__c);
            }
        }
        
        callAsyncApex(queue.Id, userIdsFromPoc);
        
    }
    
    @Future
    public static void callAsyncApex(Id queueId, Set<Id> accountPocIds){
        
        List<GroupMember> groupMemberListToInsert = new List<GroupMember>();
        
        for(Id userId : accountPocIds){
            GroupMember member = new GroupMember();
            member.GroupId = queueId;
            member.UserOrGroupId = userId;
            
            groupMemberListToInsert.add(member);
        }
       	
        try{
            insert groupMemberListToInsert;
            System.debug('User is added into Queue');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    
    
    
    
}