public class Employee {
    
    Integer employeeId;
    String employeeFullName;
    String role;
    Decimal salary;
    Decimal bonus;
    
    public void setData(Integer employeeId, String employeeFullName, String role, Decimal salary, Decimal bonus){
        this.employeeId = employeeId;
        this.employeeFullName = employeeFullName;
        this.role = role;
        this.salary = salary;
        this.bonus = bonus;
    }
    
    public void displayData(){
        System.debug('Employee Id: '+ employeeId);
        System.debug('Employee Full Name: '+ employeeFullName);
        System.debug('Employee Role: '+ role);
        System.debug('Employee Salary: '+ salary);
        System.debug('Employee Bonus: '+ bonus);
        
        System.debug('Employee Net Salary: '+ (salary + bonus));
    }
}