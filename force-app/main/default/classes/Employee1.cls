public class Employee1 extends Person {

    String employeeId;
    Decimal employeeSalary;
    
    //Method Overloading
    public void setData(String personName, Integer personAge, String personGender, String empId, Decimal salary){
        setData(personName, personAge, personGender);
        employeeId = empId;
        employeeSalary = salary;
    }
    
    //Method Overriding
    override public void displayData(){
        super.displayData();
        System.debug('Employee Id: '+ employeeId);
        System.debug('Employee Salary: '+ employeeSalary);
    }
}