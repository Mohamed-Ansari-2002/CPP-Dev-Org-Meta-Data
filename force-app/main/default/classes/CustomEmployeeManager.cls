public class CustomEmployeeManager {

    public void createEmployee(String name, Date joiningDate, Decimal salary, String role){
        Employee__c employee = new Employee__c();
        employee.Name = name;
        employee.Date__c = joiningDate;
        employee.Salary__c = salary;
        employee.Role__c = role;
        
        try{
            insert employee;
            System.debug('Record inserted successfully!!!');
        }catch(DmlException e){
            System.debug(e.getMessage());
        }
    }
    
    public void updateEmployee(Id empId, Date joiningDate, Decimal salary){
        Employee__c employee = new Employee__c();
        employee.Id = empId;
        employee.Date__c = joiningDate;
        employee.Salary__c = salary;
        
        try{
            update employee;
            System.debug('Record updated successfully!!!');
        }catch(DmlException e){
            System.debug(e.getMessage());
        }
    }
    
    public void deleteEmployee(Id empId){
        Employee__c employee = new Employee__c();
        employee.Id = empId;
        
        try{
            delete employee;
            System.debug('Record deleted successfully!!!');
        }catch(DmlException e){
            System.debug(e.getMessage());
        }
    }
}