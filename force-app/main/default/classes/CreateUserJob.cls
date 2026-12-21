public class CreateUserJob implements Queueable{

    Id profileId;
    public CreateUserJob(Id profileId){
        this.profileId = profileId;
    }
    
    public void execute(QueueableContext qc){
        User user = new User();
        
        user.FirstName = 'James';
        user.LastName = 'Goslin';
        user.Email = 'james.goslin@abc.com';
        user.Username = 'james.goslin@abc.com';
        user.Alias = 'jgos';
        user.TimeZoneSidKey = 'Asia/Kolkata';
        user.LocaleSidKey = 'en_US';
        user.EmailEncodingKey = 'UTF-8';
        user.ProfileId = profileId;
        user.LanguageLocaleKey = 'en_US';
        
        insert user;
    }
}