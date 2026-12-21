public class SetupNonSetupExample {
    
    public static void createUserAsync(){
        //Setup Operation
        Profile profile = [SELECT Id, Name
                           FROM Profile
                           WHERE Name = 'Standard User'
                           LIMIT 1];
        
        System.debug('Profile Id: ' + profile.Id);
        System.debug('Profile Name: ' + profile.Name);
        
        // Non-setup operation
        CreateUserJob userJob = new CreateUserJob(profile.Id);
        System.enqueueJob(userJob);
    }
    
    //--------------------------------------------------------------------------------------------------------------------------------------------
    //Scenario:
    //When a new Account is inserted, it has an OwnerId (usually a User).
    //Business requirement: Add that User as a member of a specific Queue (e.g., Account Review Queue).
    //Problem:
    //Account = non-setup object
    //GroupMember (Queue Member) = setup object
    //Doing both in same sync transaction → Mixed DML Exception\
    
    public static void addOwnerToQueueMember(List<Account> newAccountList){
        //Collect the OwnerId
        
        Set<Id> ownerIds = new Set<Id>();
        for(Account account : newAccountList){
            if(account.OwnerId != null){
                ownerIds.add(account.OwnerId);
            }
        }
        
        if(!ownerIds.isEmpty()){
            System.enqueueJob(new AddOwnersToQueueJob(ownerIds));	//Queueable
        }
    }
    
    //--------------------------------------------------------------------------------------------------------------------------------------------
    
     public static void throwMixedDML() {
        // Non-setup object
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Setup object - Group
        Group g = new Group(Name = 'Test Public Group', Type = 'Regular');
        insert g;

        // Setup object - GroupMember (links user to group)
        GroupMember gm = new GroupMember(
            GroupId = g.Id,
            UserOrGroupId = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1].Id
        );

        insert gm; 
    }
    
    //--------------------------------------------------------------------------------------------------------------------------------------------
    
    
}