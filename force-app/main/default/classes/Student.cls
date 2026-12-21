public class Student extends Person{

    String rollNumber;
    String subject;
    Integer marks;
    
    public void setData(String personName, Integer personAge, String personGender, String rollNumber, String subject, Integer marks){
        setData(personName, personAge, personGender);
        this.rollNumber = rollNumber;
        this.subject = subject;
        this.marks = marks;
    }
    
    override public void displayData(){
        super.displayData();
        System.debug('Student Roll-Number: '+ rollNumber);
        System.debug('Subject: '+ subject);
        System.debug('Marks: '+ marks);
    }
}