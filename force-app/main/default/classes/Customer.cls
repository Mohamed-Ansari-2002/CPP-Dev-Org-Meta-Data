public class Customer {

    //Instance Variables
    String customerName;
    String customerId;
    
    //Class Variable
    final static String customerCity = 'London'; //final variables are Immutable
    
    //Class Method
    public static String getCustomerCity(){
        return customerCity;
    }
    
    //Default Constructor
    public Customer(){
        System.debug('From Default Constructor');
        this.customerName = 'Mohamed Ansari';
        this.customerId = 'C101';
    }
    
    //Parameterized Constructor
    public Customer(String customerName, String customerId){ //Local Variable
        this.customerName = customerName;
        this.customerId = customerId;
    }
    
    //Instance Method
    public void displayCustomerData(){
        System.debug('Customer Name: '+ this.customerName);
        System.debug('Customer Id: '+ this.customerId);
    }
}