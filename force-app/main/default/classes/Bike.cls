public class Bike extends Engine{

    String modelNumber;
    String brandName;
    String color;
    Date dateOfDelivery;
    
    //Method Overloading
    public void setData(Integer cc, String engineType, String modelNumber, String brandName, String color, Date dateOfDelivery){
        setData(cc, engineType);
        this.modelNumber = modelNumber;
        this.brandName = brandName;
        this.color = color;
        this.dateOfDelivery = dateOfDelivery;
    }
    
    //Method Overriding
    override public void displayData(){
        super.displayData();
        System.debug('Bike Model Number: '+ modelNumber);
        System.debug('Bike Brand Name: '+ brandName);
        System.debug('Bike Color: '+ color);
        System.debug('Bike Delivery Date: '+ dateOfDelivery);
    }
    
}