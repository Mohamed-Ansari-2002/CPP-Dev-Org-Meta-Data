public without sharing class CarePointPDFDownloadController {
    
    @AuraEnabled
    public static String getPrescriptionPDFBase64(String prescriptionId) {
        try {
            PageReference pdfPage = Page.CarePointPrescriptionPDF; // your VF page name
            pdfPage.getParameters().put('id', prescriptionId);
            
            Blob pdfBlob;
            if (Test.isRunningTest()) {
                pdfBlob = Blob.valueOf('FAKE_PDF_FOR_TEST');
            } else {
                pdfBlob = pdfPage.getContent(); // renders the VF page server-side
            }
            
            return EncodingUtil.base64Encode(pdfBlob);
        } catch (Exception e) {
            throw new AuraHandledException('PDF generation failed: ' + e.getMessage());
        }
    }
}