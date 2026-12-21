public class CaseTriggerHandler {
    
    //4.When a Case is created with Priority = High, create a Task for the Case Owner with subject “Immediate Action Required.”
    public static void priorityHighCreateTask(List<Case> caseList){
        
        List<Task> taskList = new List<Task>();
        for(Case caseData : caseList){
            if(caseData.Priority == 'High'){
                Task task = new Task();
                task.OwnerId = caseData.OwnerId;
                task.WhatId = caseData.Id;
                task.Subject = 'Immediate Action Required';
                task.Priority = 'High';
                task.Status = 'Not Started';
                taskList.add(task);
            }
        }
        
        try{
            insert taskList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //When a Case is created with Priority = 'High' and no OwnerId, assign it to the Support Queue.
    public static void assignToQueue(List<Case> newCases){
        Group supportQueue = [SELECT Id
                              FROM Group
                              WHERE Type = 'Queue' AND Name = 'Support Queue' LIMIT 1];
        
        for(Case caseRecord : newCases){
            if(caseRecord.Priority == 'High' && caseRecord.OwnerId == null){
                caseRecord.OwnerId = supportQueue.Id;
            }
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Requirement:
    //When a Case is created → take the Case Owner (User)
    //Automatically assign that User into a specific Role in the Role Hierarchy (example: Support Manager role).
    
    public static void addCaseOwnerToRole(List<Case> newCaseList){
        
        Set<Id> ownerIds = new Set<Id>();
        
        for(Case caseRecord : newCaseList){
            if(caseRecord.OwnerId != null && String.valueOf(caseRecord.OwnerId).startsWith('005')){//Only get the user not queue //User Id starts with 005
                ownerIds.add(caseRecord.OwnerId);
            }
        }
        
        if(!ownerIds.isEmpty()){
            System.enqueueJob(new AssignUsersToRoleQueueableJob(ownerIds));
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    /*
* Whenever a Case is created and the field Support_Owner__c (Lookup to User) is filled, 
* add that user to the queue Premium Support Queue. 
* If the Priority is High, assign the case owner to the queue immediately(Case.OwnerId = queueId). 
* Otherwise, just add the user to the queue without changing case owner.
*/
    public static void addUserToQueueAndAssignOwner(List<Case> newCaseList){
        
        Group premiumSupportqueue = [SELECT Id, Name
                                     FROM Group
                                     WHERE Type = 'Queue' AND Name = 'Premium Support Queue' LIMIT 1];
        
        Set<Id> supportOwnerIds = new Set<Id>();
        List<Case> casesToUpdate = new List<Case>();
        
        for(Case caseRecord : newCaseList){
            if(caseRecord.Support_Owner__c != null){
                supportOwnerIds.add(caseRecord.Support_Owner__c);
            }
            
            if(caseRecord.Priority == 'High'){
                Case caseInstance = new Case();
                caseInstance.Id = caseRecord.Id;
                caseInstance.OwnerId = premiumSupportqueue.Id;
                System.debug('Priortiy High Case!!!');
                
                casesToUpdate.add(caseInstance);
            }
        }
        
        try{
            update casesToUpdate;
            System.debug('Case Record is Updated!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        if(!supportOwnerIds.isEmpty()){
            callAsyncApex(premiumSupportqueue.Id, supportOwnerIds);
        }
    }
    
    @Future
    public static void callAsyncApex(Id queueId, Set<Id> userIds){
        
        List<GroupMember> groupMemberListToInsert = new List<GroupMember>();
        
        for(Id userId : userIds){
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