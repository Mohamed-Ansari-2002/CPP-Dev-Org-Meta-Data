public class CustomMetaDataType {
    
    public static void displayDiscountConfigs(){
        List<Discount_Config__mdt> discountConfigs = [SELECT MasterLabel, Discount_Percentage__c, Active__c, Region__c
                                                      FROM Discount_Config__mdt
                                                      WHERE Active__c = true];
        
        for(Discount_Config__mdt config : discountConfigs){
            System.debug('Master Label: ' + config.MasterLabel + ' Discount Percentage: ' + config.Discount_Percentage__c + '%');
        }
    }
}