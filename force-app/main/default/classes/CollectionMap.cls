public class CollectionMap {
    
    //Map Basic Methods and Iteration using Primitive Type
    public static void method1(){
        
        Map<Integer, String> mapString = new Map<Integer, String>();
        
        mapString.put(1, 'Core Java');
        mapString.put(1, 'J2EE'); //Over-Written
        mapString.put(2, 'HTML');
        mapString.put(3, 'CSS');
        mapString.put(4, 'React-JS');
        mapString.put(5, 'Angular');
        mapString.put(6, 'JavaScript');
        
        System.debug('Key Set => ' + mapString.keySet());	//Print the Keys
        System.debug('Values => ' + mapString.values());	//Print the Values
        System.debug('Contains Key => ' + mapString.containsKey(5)); //Returns Boolean
        System.debug('Size => ' + mapString.size());
        System.debug('Get - Value => ' + mapString.get(4));	//Return the value
        //System.debug('Remove => ' + mapString.remove(1));
        
        //Printing the values by Keys.
        for(Integer i = 1; i <= mapString.size(); i++){
            System.debug(i +' ==> ' + mapString.get(i));
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Printing List of String Values using Keys.
    public static void method2(){
        List<String> stringRecord1 = new List<String>{'Java', 'Python', 'Ruby'};
            List<String> stringRecord2 = new List<String>{'HTML', 'CSS', 'JavaScript'};
                List<String> stringRecord3 = new List<String>{'React Js', 'Angular'};
                    
                    Map<Integer, List<String>> mapString = new Map<Integer, List<String>>();
        mapString.put(1, stringRecord1);
        mapString.put(2, stringRecord2);
        mapString.put(3, stringRecord3);
        
        for(Integer i = 1; i<= mapString.size(); i++){
            System.debug(i + ' ==> ' + mapString.get(i));
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Print the sObject value of Account using Map.
    public static void method3(){
        Map<Id, Account> mapAccount = new Map<Id, Account>([SELECT Id, Name, Industry
                                                            FROM Account
                                                            WHERE Name LIKE 'Acc%']);
        
        //Using keys(Id) to print the values.
        for(Id accountId : mapAccount.keySet()){
            Account account = mapAccount.get(accountId);
            System.debug('Account Id: ' + accountId + ' Account Name: ' + account.Name);
        }
        
        //Using values to print the value.
        for(Account account : mapAccount.values()){
            System.debug('Account Name: ' + account.Name);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Print the Contact Name only if the record has have Account Related record using Map.
    public static void method4(){
        Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id 
                                                            FROM Account
                                                            WHERE Type = 'Customer - Direct']);
        
        Map<Id, Contact> contactMap = new Map<Id, Contact>([SELECT FirstName, LastName
                                                            FROM Contact
                                                            WHERE AccountId IN :accountMap.keySet()]);
        
        for(Contact contact : contactMap.values()){
            System.debug('First Name: ' + contact.FirstName + ' Last Name: ' + contact.LastName);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
   
    
    
}