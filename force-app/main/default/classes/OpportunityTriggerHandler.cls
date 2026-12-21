public class OpportunityTriggerHandler {
    
    /*public static void postMessageOnChatterUponInsert(List<Opportunity> opportunityList){
Id chatterGroupId = [SELECT Id
FROM CollaborationGroup
WHERE Name = 'Sales Group' LIMIT 1].Id;

List<FeedItem> chatterFeedItemList = new List<FeedItem>();

for(Opportunity opp : opportunityList){
if(opp.StageName == 'Closed Won'){
FeedItem chatterFeedItem = new FeedItem();
chatterFeedItem.parentId = chatterGroupId;
chatterFeedItem.body = 'We happy to announce that we have won' + opp.Name;
chatterFeedItemList.add(chatterFeedItem);
}
}

if(chatterFeedItemList.size() > 0){
insert chatterFeedItemList;
}
}

public static void postMessageOnChatterUponUpdate(List<Opportunity> opportunityList, Map<Id, Opportunity> oldMap){
Id chatterGroupId = [SELECT Id
FROM CollaborationGroup
WHERE Name = 'Sales Group' LIMIT 1][0].Id;

List<FeedItem> chatterFeedItemList = new List<FeedItem>();

for(Opportunity opp : opportunityList){
Opportunity oldRecord = oldMap.get(opp.Id);
if(opp.StageName == 'Closed Won' && oldRecord.StageName != 'Closed Won'){
FeedItem chatterFeedItem = new FeedItem();
chatterFeedItem.parentId = chatterGroupId;
chatterFeedItem.body = 'We happy to announce that we have won' + opp.Name;
chatterFeedItemList.add(chatterFeedItem);
}
}

if(chatterFeedItemList.size() > 0){	//Many programmers will follow this approach as a best practice.
insert chatterFeedItemList;
}
}*/
    
    public static void postMessageOnChatter(List<Opportunity> opportunityList, Map<Id, Opportunity> oldMap){
        Id chatterGroupId = [SELECT Id
                             FROM CollaborationGroup
                             WHERE Name = 'Sales Group' LIMIT 1].Id;
        
        List<FeedItem> chatterFeedItemList = new List<FeedItem>();
        
        for(Opportunity opp : opportunityList){
            if(Trigger.isInsert && opp.StageName == 'Closed Won'){
                FeedItem chatterFeedItem = new FeedItem();
                chatterFeedItem.parentId = chatterGroupId;
                chatterFeedItem.body = 'We happy to announce that we have won ' + opp.Name;
                chatterFeedItemList.add(chatterFeedItem);
            }
            
            if(Trigger.isUpdate){
                Opportunity oldRecord = oldMap.get(opp.Id);
                if(opp.StageName == 'Closed Won' && oldRecord.StageName != 'Closed Won'){
                    FeedItem chatterFeedItem = new FeedItem();
                    chatterFeedItem.parentId = chatterGroupId;
                    chatterFeedItem.body = 'We happy to announce that we have won ' + opp.Name;
                    chatterFeedItemList.add(chatterFeedItem);
                }
            }
        }
        
        if(chatterFeedItemList.size() > 0){
            insert chatterFeedItemList;
        }        
    }
    
    //---------------------------------------------------------------------------------------------------------------------------
    
    //1. Whenever an Opportunity is updated to Stage = Closed Won,
    //Update the related Account → set field Last_Closed_Won_Date__c to the Opportunity’s CloseDate.
    //Create a Task record assigned to the Opportunity Owner with the subject “Follow up with customer after Closed Won”.
    public static void opportunityStageUpdateCreateTask(List<Opportunity> opportunityList, Map<Id, Opportunity> oldMap){
        
        /* List<Task> taskList = new List<Task>();
List<Account> accountList = new List<Account>();

for(Opportunity opp : opportunityList){
Opportunity existingRecords = oldMap.get(opp.Id);
if(opp.StageName == 'Closed Won' && existingRecords.StageName != 'Closed Won' && opp.AccountId != null){
Account account = new Account();
account.Id = opp.AccountId;
account.Last_Closed_Won_Date__c = opp.CloseDate;
accountList.add(account);

Task task = new Task();
task.OwnerId = opp.OwnerId;
task.WhatId = opp.Id;
task.Subject = 'Follow up with customer after Closed Won';
task.Priority = 'High';
task.Status = 'Not Started';
taskList.add(task);
}
}

try{
update accountList;
insert taskList;
}catch(DmlException ex){
System.debug('Exception Occured : ' + ex.getMessage());
} 
}*/
        
        
        Set<Id> accountIds = new Set<Id>();
        
        List<Task> taskList = new List<Task>();
        List<Account> accountList = new List<Account>();
        
        for(Opportunity opp : opportunityList){
            Opportunity existingRecords = oldMap.get(opp.Id);
            if(opp.StageName == Label.Closed_Won && existingRecords.StageName != Label.Closed_Won && opp.AccountId != null){
                accountIds.add(opp.AccountId);
            }
        }
        
        Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, Last_Closed_Won_Date__c
                                                            FROM Account
                                                            WHERE Id IN :accountIds]);
        
        for(Opportunity opp : opportunityList){
            if(accountMap.containsKey(opp.AccountId)){
                //System.debug('Account Field...');
                Account account = accountMap.get(opp.AccountId);
                account.Last_Closed_Won_Date__c = opp.CloseDate;
                accountList.add(account);
                
                //System.debug('Task creation...');
                Task task = new Task();
                task.OwnerId = opp.OwnerId;
                task.WhatId = opp.Id;
                task.Subject = 'Follow up with customer after Closed Won';
                task.Priority = 'High';
                task.Status = 'Not Started';
                taskList.add(task);
            }
        }
        
        try{
            update accountList;
            insert taskList;
        }catch(DmlException ex){
            System.debug('Exception Occured : ' + ex.getMessage());
        } 
    }//----> Code Ends Here... */
    
    //---------------------------------------------------------------------------------------------------------------------------
    
    //3.If Opportunity Amount > 1,00,00,000 (1 crore), restrict the update and show an error.
    public static void opportunityAmount(List<Opportunity> oppList){
        for(Opportunity opp : oppList){
            if(opp.Amount > 10000000 ){
                opp.addError('Amount is greater that 10000000 not allowed to update');
            }
        }
    }
    
    //---------------------------------------------------------------------------------------------------------------------------
    
    //5.If Opportunity is marked as Closed Lost, update a custom field Lost_Reason__c.
    public static void stageClosedLostUpdateReason(List<Opportunity> opportunityList){
        
        String reason = 'Lost the Deal!!!';
        
        for(Opportunity opp : opportunityList){
            if(opp.StageName == 'Closed Lost'){
                opp.Lost_Reason__c = reason;
            }
        }
    }
    
    //---------------------------------------------------------------------------------------------------------------------------
    
    //Sending Email Task:		//ERROR...
    public static void afterInsert(List<Opportunity> newOpportunities){
        Opportunity_Email_Settings__c settings = Opportunity_Email_Settings__c.getOrgDefaults();
        
        if(settings == null || settings.Enable_Email__c == false){
            System.debug('Email notifications are disabled via Custom Setting.');
            return; // Do nothing if disabled
        }
        
        // Fetch Email Template ID
        Id templateId = [SELECT Id, DeveloperName, Folder.Name
                         FROM EmailTemplate
                         WHERE DeveloperName = 'New_Opportunity_Template' AND Folder.Name = 'AW Templates' LIMIT 1].Id;
        
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        //Messaging.SingleEmailMessage → used for sending individual or bulk emails.
        //Messaging.sendEmail() → method that actually sends the email.
        
        for(Opportunity opp : newOpportunities){
            // Create Email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setTargetObjectId(opp.OwnerId);	//Recipient (must be Contact, Lead, or User)
            email.setTemplateId(templateId);		//Attach Email Template
            email.setWhatId(opp.Id);				//Pass Opportunity record for merge fields
            email.setSaveAsActivity(false);			//Prevents email activity record
            
            emails.add(email);
        }
        
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
            System.debug('Email notifications sent for Opportunities.');
        }
    }
    
    //==========================================================================================================================================
    
    //Opportunities Closed Won → Send Summary Email using Batch.
    public static void handleAfterUpdate(List<Opportunity> newOpportunityList, Map<Id, Opportunity> opportunityOldMap){
        
        Set<Id> opportunityIds = new Set<Id>();
        
        for(Opportunity opportunity : newOpportunityList){
            Opportunity existingOpportunityRecords = opportunityOldMap.get(opportunity.Id);
            
            if(opportunity.StageName == 'Closed Won' && existingOpportunityRecords.StageName != 'Closed Won'){
                opportunityIds.add(opportunity.Id);
            }
        }
        
        if(!opportunityIds.isEmpty()){
            ClosedWonSummaryBatch batchJob = new ClosedWonSummaryBatch(opportunityIds);
            Database.executeBatch(batchJob, 10);
        }
    }
    
    //==========================================================================================================================================
    
    public static void rollUpSelfLookup(List<Opportunity> opportunityList){
        Set<Id> oppIds = new Set<Id>(); //Parent ID's
        
        for(Opportunity opp : opportunityList){
            if(opp.Parent_Opportunity__c != null){	//Fetching Parent ID's
                oppIds.add(opp.Parent_Opportunity__c);
            }
        }
        
        List<AggregateResult> existingAmount = [SELECT Parent_Opportunity__c, SUM(Amount) totalAmount
                                                FROM Opportunity
                                                WHERE Parent_Opportunity__c IN :oppIds
                                                GROUP BY Parent_Opportunity__c];
        
        System.debug(existingAmount);	//Parent Id, Child Sum of - Amount
        
        Map<Id, Decimal> amountMap = new Map<Id, Decimal>();
        
        for(AggregateResult aggregateResult : existingAmount){
            Decimal totalAmount = (Decimal) aggregateResult.get('totalAmount');
  			Id parentId = (Id)aggregateResult.get('Parent_Opportunity__c');	//Parent Id
            
            amountMap.put(parentId, totalAmount);	//Parent Id, child SUM Amount
        }
        
        System.debug(amountMap);	//Parent Id, Child Sum of - Amount
        
        List<Opportunity> opportunityNewList = new List<Opportunity>();
        
        for(Id oppId : amountMap.keySet()){
            Opportunity opportunity = new Opportunity();
            opportunity.Id = oppId;	//Assigning Parent Id
            opportunity.Amount = amountMap.get(oppId);	//Assigning Child Sum Amount
            opportunityNewList.add(opportunity);   
        }
        
        try{
            update opportunityNewList;
            System.debug('Updated Successfully');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //==========================================================================================================================================
    
    
    
    
    
    
    
}