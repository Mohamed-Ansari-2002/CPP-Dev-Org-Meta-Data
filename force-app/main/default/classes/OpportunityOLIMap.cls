public class OpportunityOLIMap {
    
    //Scenario: Build a Map<Id, List<OpportunityLineItem>> (Opportunity → OLIs)
    public static void buildOppToOLIMap(){
        //Step 1: Fetch all OLIs with their parent Opportunity
        List<OpportunityLineItem> oliList = [SELECT Id, OpportunityId, Quantity, UnitPrice, TotalPrice, PricebookEntry.Product2.Name
                                             FROM OpportunityLineItem
                                             WHERE OpportunityId != null];
        
        //Step 2: Create a map to group OLIs by Opportunity
        Map<Id, List<OpportunityLineItem>> opportunityLineItemMap = new Map<Id, List<OpportunityLineItem>>();
        
        //Step 3: Iterate and group
        for(OpportunityLineItem oli : oliList){
            if(!opportunityLineItemMap.containsKey(oli.OpportunityId)){
                opportunityLineItemMap.put(oli.OpportunityId, new List<OpportunityLineItem>());
            }else{
                opportunityLineItemMap.get(oli.OpportunityId).add(oli);
            }
        }
        
        for(Id oppId : opportunityLineItemMap.keySet()){
            System.debug('Opportunity Id: ' + oppId);
            
            List<OpportunityLineItem> lineItems = opportunityLineItemMap.get(oppId);
            
            for(OpportunityLineItem lineItem : lineItems){
                System.debug(
                    '   OLI Id: ' + lineItem.Id + 
                    ' | Product: ' + lineItem.PricebookEntry.Product2.Name + 
                    ' | Quantity: ' + lineItem.Quantity + 
                    ' | UnitPrice: ' + lineItem.UnitPrice + 
                    ' | Total: ' + lineItem.TotalPrice
                );
            }
        }
    }

}