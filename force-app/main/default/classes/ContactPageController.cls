public class ContactPageController {
    
    public ContactPageController(ApexPages.StandardController controller){
        
    }
    
    public PageReference moveToPage1(){
        return Page.ContactInformationPage1;
    }
    
    public PageReference moveToPage2(){
        return Page.ContactAddressInformationPage2;
    }
    
    public PageReference moveToPage3(){
        return Page.ContactAdditionalInformationPage3;
    }
    
    public PageReference moveToPage4(){
        return Page.ContactDescriptionInformationPage4;
    }
}