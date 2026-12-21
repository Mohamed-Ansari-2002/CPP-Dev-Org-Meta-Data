@isTest
class DemoTestClass101 {
    
    @testSetup //Will have entire class
    static void initializationData(){
        System.debug('From Initialization');
        Contact contact = new Contact(FirstName = 'Marc', LastName = 'Beniof');
        try{
            insert contact;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        for(Contact con : [SELECT FirstName, LastName FROM Contact]){
            System.debug('FirstName: ' + con.FirstName + ' LastName: ' + con.LastName);
        }
    }
    
    @isTest	//This own his own data only within this method
    static void method1(){
        System.debug('From Method - 1');
        Contact contact = new Contact(FirstName = 'Harry', LastName = 'Potter');
        try{
            insert contact;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        for(Contact con : [SELECT FirstName, LastName FROM Contact]){
            System.debug('FirstName: ' + con.FirstName + ' LastName: ' + con.LastName);
        }
    }
    
    @isTest
    static void method2(){
        System.debug('From Method - 2');
        Contact contact = new Contact(FirstName = 'James', LastName = 'Goslin');
        try{
            insert contact;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        for(Contact con : [SELECT FirstName, LastName FROM Contact]){
            System.debug('FirstName: ' + con.FirstName + ' LastName: ' + con.LastName);
        }
    }
}