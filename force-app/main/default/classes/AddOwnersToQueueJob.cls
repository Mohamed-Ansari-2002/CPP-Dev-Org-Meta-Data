public class AddOwnersToQueueJob implements Queueable{

    Set<Id> ownerIds;
    
    public AddOwnersToQueueJob(Set<Id> ownerIds){
        this.ownerIds = ownerIds;
    }
    
    public void execute(QueueableContext context){
        
        Group queue = [SELECT Id
                       FROM Group
                       WHERE Type = 'Queue' AND Name = 'Account Queue' LIMIT 1];
        
        List<GroupMember> membersToAdd = new List<GroupMember>();
        
        for(Id ownerId: ownerIds){
            GroupMember member = new GroupMember(GroupId = queue.Id, UserOrGroupId = ownerId);
            membersToAdd.add(member);            
        }
        
        if(!membersToAdd.isEmpty()){
            insert membersToAdd; //Setup DML Runs in ASYNC 
        }
    }
}