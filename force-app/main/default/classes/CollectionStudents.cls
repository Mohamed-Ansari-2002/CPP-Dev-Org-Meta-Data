public class CollectionStudents {
    
    public static void createStudents(Integer numberOfStudentsRecords, Integer totalMarks, String gender){
        List<Student__c> studentList = new List<Student__c>();
        
        for(Integer i = 1; i <= numberOfStudentsRecords; i++){
            Student__c student = new Student__c();
            student.Name = 'Student'+ i;
            student.Total_Marks__c = totalMarks;
            student.Gender__c = gender;
            
            studentList.add(student);
        }
        
        try{
            insert studentList;
            System.debug('Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public static void updateStudents(Integer totalMarks, String gender){
        List<Student__c> studentList = [SELECT Id, Name FROM Student__c
                                        WHERE Name LIKE 'Student%'];
        
        for(Student__c students : studentList){
            students.Total_Marks__c = totalMarks;
            students.Gender__c = gender;
        }
        
        try{
            update studentList;
            System.debug('Record Updated');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public static void deleteStudents(){
        List<Student__c> studentList = [SELECT Id, Name FROM Student__c
                                        WHERE Name LIKE 'Student%'];
        
        try{
            delete studentList;
            System.debug('Record Deleted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}