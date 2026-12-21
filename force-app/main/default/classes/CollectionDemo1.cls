public class CollectionDemo1 {

    public static void listDemo(){
        List<Integer> intList = new List<Integer>();
        intList.add(33);
        intList.add(11);
        intList.add(22);
        intList.add(11);
        
        System.debug(intList);
        
        for(Integer i = 0; i < intList.size(); i++){
            //intList[i] = intList[i] + 10;
            System.debug(intList[i]);
        }
        
        //Enhanced for loop
        for(Integer i : intList){
            //sum = sum + i;
            System.debug(i);
        }
    }
    
    public static void listDemo2(){
        List<String> intList = new List<String>{'Phil', 'Smith', 'Fumiko', 'Suziki', 'James', 'Smith'};
    }
    
    public static void setDemo(){
        Set<Integer> intSet = new Set<Integer>();
        intSet.add(33);
        intSet.add(11);
        intSet.add(22);
        intSet.add(5);
        intSet.add(42);
        
        System.debug(intSet); //Expected result 5 11 22 33 42 - Internally it uses sorted order.
        
        if(intSet.contains(52)){
            System.debug('Found');
        }else{
            System.debug('Not Found');
        }
        
        for(Integer i : intSet){
            System.debug(i); //33 11 22 5 42 //uses Linked Hash Set.
        }
        
        //Can use object for allow all type of values.
        Set<object> setObject = new Set<object>();
        setObject.add(22);
        setObject.add('String');
        setObject.add(null);
        
        System.debug(setObject);
    }
    
    public static void mapDemo(){
        Map<String, String> addressMap = new Map<String, String>();
        addressMap.put('street', 'Queens');
        addressMap.put('City', 'London');
        addressMap.put('Country', 'UK');
        
        addressMap.put(null, 'Hi');
        addressMap.put('Test', null);
        
        String key = null;
        
        /*if(addressMap.containsKey(key)){
            System.debug(addressMap.get(key));
        }*/
        
        Map<String, String> addressMap2 = addressMap.clone();	//Cloning the Map.
           
        System.debug('Keys and Values => ' + addressMap);
        System.debug('Keys => ' + addressMap.keySet());
        System.debug('Values => ' + addressMap.values());
        System.debug('Map Size => ' + addressMap.size());
        System.debug('Checking equals => ' + addressMap.equals(addressMap2));
        System.debug('Empty or Not => ' + addressMap.isEmpty());
        System.debug('Empty or Not => ' + addressMap2.isEmpty());
    }
}