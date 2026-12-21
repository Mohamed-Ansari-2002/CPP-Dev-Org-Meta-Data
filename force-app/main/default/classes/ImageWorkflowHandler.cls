public class ImageWorkflowHandler {

    public static void updateWorkflow(List<Image_Analysis__c> newList,Map<Id, Image_Analysis__c> oldMap) {

        for (Image_Analysis__c img : newList) {

             //STAGE 1 UPLOADED IMAGE

            if (Trigger.isInsert) {

                img.Patient_Workflow_Stage__c ='Uploaded Image';
                img.Patient_Workflow_Progress__c =20;
            }

            //STAGE 2 REQUESTED FOR APPOINTMENT

            if (img.Doctor_Needed__c == true &&(oldMap == null || oldMap.get(img.Id).Doctor_Needed__c != true)) {

                img.Patient_Workflow_Stage__c ='Requested for Appointment';
                img.Patient_Workflow_Progress__c =40;
            }


            //STAGE 2 ALTERNATIVE DOCTOR NOT NEEDED

            if (img.Doctor_Needed__c == false) {

                img.Patient_Workflow_Stage__c ='Uploaded Image';
                img.Patient_Workflow_Progress__c =100;
            }
        }
    }
}//by zahir