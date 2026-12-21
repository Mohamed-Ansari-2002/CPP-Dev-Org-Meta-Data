public class FutureDemo {
    
    public static void getReady(){
        System.debug('Getting ready....');
    }
    public static void doBreakfast(){
        System.debug('Doing breakfast....');
    }
    public static void travelToOffice(){
        System.debug('Travelling to Office....');
    }
    public static void doWork(){
        System.debug('Busy at work....');
    }
    @Future(callout = true)
    public static void doBikeService(List<String> messages){
        List<Account> accList = [SELECT Id, Name
                                 FROM Account];
        System.debug('Bike is getting Serviced....');
    }
}