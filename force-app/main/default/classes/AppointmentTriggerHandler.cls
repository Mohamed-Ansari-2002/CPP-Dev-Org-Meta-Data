public class AppointmentTriggerHandler {

    public static void sendScheduledEmails(
        List<Appointment__c> appList,
        Map<Id, Appointment__c> oldMap
    ) {

        Set<Id> patientIds = new Set<Id>();

        // Collect Patient IDs
        for (Appointment__c app : appList) {

            Appointment__c oldRec = oldMap.get(app.Id);

            Boolean isNewScheduled =
                app.Appointment_Status__c == 'Scheduled' &&
                oldRec == null;

            Boolean isUpdatedToScheduled =
                app.Appointment_Status__c == 'Scheduled' &&
                oldRec != null &&
                oldRec.Appointment_Status__c != 'Scheduled';

            if (
                (isNewScheduled || isUpdatedToScheduled) &&
                app.Patient__c != null
            ) {
                patientIds.add(app.Patient__c);
            }
        }

        if (patientIds.isEmpty()) {
            return;
        }

        // Fetch Patient Details
        Map<Id, Patient__c> patientMap = new Map<Id, Patient__c>([
            SELECT
                Id,
                First_Name__c,
                Last_Name__c,
                Email__c
            FROM Patient__c
            WHERE Id IN :patientIds
        ]);

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        // Fetch Org Wide Email Address
        OrgWideEmailAddress[] owea = [
            SELECT Id
            FROM OrgWideEmailAddress
            WHERE Address = 'mohamedansari1410@gmail.com'
            LIMIT 1
        ];

        // Create Emails
        for (Appointment__c app : appList) {

            Appointment__c oldRec = oldMap.get(app.Id);

            Boolean isNewScheduled =
                app.Appointment_Status__c == 'Scheduled' &&
                oldRec == null;

            Boolean isUpdatedToScheduled =
                app.Appointment_Status__c == 'Scheduled' &&
                oldRec != null &&
                oldRec.Appointment_Status__c != 'Scheduled';

            if (isNewScheduled || isUpdatedToScheduled) {

                Patient__c pat = patientMap.get(app.Patient__c);

                if (pat != null && pat.Email__c != null) {

                    Messaging.SingleEmailMessage mail =
                        new Messaging.SingleEmailMessage();

                    mail.setToAddresses(
                        new String[] { pat.Email__c }
                    );

                    mail.setSubject(
                        'Your Appointment Has Been Scheduled'
                    );

                    // Org Wide Email
                    if (!owea.isEmpty()) {
                        mail.setOrgWideEmailAddressId(
                            owea[0].Id
                        );
                    }

                    mail.setReplyTo(
                        'mohamedansari1410@gmail.com'
                    );

                    

                    // HTML EMAIL BODY
                    String htmlBody =

                        '<html>' +
                        '<body style="margin:0;padding:0;background-color:#f4f6f9;font-family:Arial,sans-serif;">' +

                        '<table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f4f6f9;padding:30px;">' +

                        '<tr>' +
                        '<td align="center">' +

                        '<table width="600" cellpadding="0" cellspacing="0" style="background:#ffffff;border-radius:12px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,0.1);">' +

                        // HEADER
                        '<tr>' +
                        '<td style="background:#0b5ed7;padding:25px;text-align:center;color:white;">' +

                        '<h1 style="margin:0;font-size:28px;">CarePoint Portal</h1>' +

                        '<p style="margin-top:8px;font-size:14px;">Healthcare Appointment Management System</p>' +

                        '</td>' +
                        '</tr>' +

                        // BODY
                        '<tr>' +
                        '<td style="padding:35px;">' +

                        '<h2 style="color:#333;margin-top:0;">Hello ' +
                        pat.First_Name__c + ' ' +
                        pat.Last_Name__c +
                        ',</h2>' +

                        '<p style="font-size:15px;color:#555;line-height:1.6;">' +
                        'Your appointment has been successfully scheduled. ' +
                        'Please review your appointment details below.' +
                        '</p>' +

                        // DETAILS TABLE
                        '<table width="100%" cellpadding="12" cellspacing="0" style="margin-top:25px;border:1px solid #e5e5e5;border-radius:8px;border-collapse:collapse;">' +

                        '<tr>' +
                        '<td style="background:#f8f9fa;font-weight:bold;width:200px;border:1px solid #e5e5e5;">Appointment Date</td>' +

                        '<td style="border:1px solid #e5e5e5;">' +
                        String.valueOf(app.Appointment_Date__c) +
                        '</td>' +
                        '</tr>' +

                        '<tr>' +
                        '<td style="background:#f8f9fa;font-weight:bold;border:1px solid #e5e5e5;">Appointment Time</td>' +

                        '<td style="border:1px solid #e5e5e5;">' +
                        String.valueOf(app.Appointment_Time__c) +
                        '</td>' +
                        '</tr>' +

                        '<tr>' +
                        '<td style="background:#f8f9fa;font-weight:bold;border:1px solid #e5e5e5;">Appointment Status</td>' +

                        '<td style="border:1px solid #e5e5e5;color:green;font-weight:bold;">Scheduled</td>' +
                        '</tr>' +

                        '</table>' +

                        '<p style="margin-top:30px;font-size:14px;color:#666;line-height:1.7;">' +
                        'Please arrive at least 15 minutes before your scheduled appointment time. ' +
                        'If you need any assistance, feel free to contact our support team.' +
                        '</p>' +

                        // BUTTON
                        '<div style="margin-top:30px;text-align:center;">' +

                        '<a href="#" style="background:#0b5ed7;color:white;padding:14px 24px;text-decoration:none;border-radius:6px;font-size:14px;font-weight:bold;display:inline-block;">' +

                        'View Appointment' +

                        '</a>' +
                        '</div>' +

                        '</td>' +
                        '</tr>' +

                        // FOOTER
                        '<tr>' +
                        '<td style="background:#f8f9fa;padding:20px;text-align:center;font-size:12px;color:#888;">' +

                        '© 2026 CarePoint Portal. All Rights Reserved.<br/>' +

                        'Support: mohamedansari1410@gmail.com' +

                        '</td>' +
                        '</tr>' +

                        '</table>' +

                        '</td>' +
                        '</tr>' +
                        '</table>' +

                        '</body>' +
                        '</html>';

                    mail.setHtmlBody(htmlBody);

                    emails.add(mail);
                }
            }
        }

        // Send Emails
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}