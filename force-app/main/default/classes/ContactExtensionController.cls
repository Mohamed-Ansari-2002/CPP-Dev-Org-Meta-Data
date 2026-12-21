public class ContactExtensionController {

    public ContactExtensionController(ApexPages.StandardController controller){
        
    }
    
    public PageReference moveToPage1(){
        return Page.page1;	//Page.nameOfTheVFPage
    }
    
    public PageReference moveToPage2(){
        return Page.page2;
    }
}