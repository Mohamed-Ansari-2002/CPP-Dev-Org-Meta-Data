public class ResourceHandler {

    public static void assignProjectManagerToResource(List<Resource__c> newResource){
        
        String firstName = 'Preethi';
        String location = 'Chennai';
        Id manager  = [SELECT Id
                       FROM User
                       WHERE FirstName = :firstName][0].Id;
        
        List<Resource__c> resourceList = new List<Resource__c>();
        
        for(Resource__c resource : newResource){
            if(resource.Preferred_Location__c == location){
                resource.Manager__c = manager;
                resourceList.add(resource);
            }
        }
    }
}