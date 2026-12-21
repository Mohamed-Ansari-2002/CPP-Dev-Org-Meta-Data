public class AssignUsersToRoleQueueableJob implements Queueable{
    
    Set<Id> userIds;
    
    public AssignUsersToRoleQueueableJob( Set<Id> userIds){
        this.userIds = userIds;
    }
    
    public void execute(QueueableContext context){
        UserRole role = [SELECT Id
                         FROM UserRole
                         WHERE Name = 'Support Manager' LIMIT 1];
        
        List<User> usersToUpdate = [SELECT Id, UserRoleId
                                    FROM User
                                    WHERE Id IN :userIds];
        
        for(User updateUser : usersToUpdate){
            updateUser.UserRoleId = role.Id;
        }
        
        if(!usersToUpdate.isEmpty()){
            update usersToUpdate;
        }
    }
}