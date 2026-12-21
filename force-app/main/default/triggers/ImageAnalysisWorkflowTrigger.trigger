trigger ImageAnalysisWorkflowTrigger on Image_Analysis__c (before insert,before update) {
    
    ImageWorkflowHandler.updateWorkflow(Trigger.new,Trigger.oldMap);

}//by zahir