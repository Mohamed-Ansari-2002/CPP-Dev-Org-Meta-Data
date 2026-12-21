public class CustomSettingList {
    
    //List Custom Setting
    public static Decimal getTaxRate(String countryName){
        CountryTaxConfig__c config = CountryTaxConfig__c.getValues(countryName);
        
        return config.TaxRate__c;
    }
}