virtual public class Person {	//Add virtual or abstract before the access modifier for the inheritance.
    
    //State -> instance variables (properties/attributes)
    //Syntax
    //type <variableName>; camelCase
    //By Default Access Modifier is private.
    String personName;
    Integer personAge;
    String personGender;
    
    //Behavior -> methods (perform operations)
    // access-specifier return-type <method-name>([Optional list of parameters]){
    //code
    //}
    
    public void setData(String personName, Integer personAge, String personGender){
        this.personName = personName;
        this.personAge = personAge;
        this.personGender = personGender;
    }
    
    //Instance methods(Non-Static Method)
    virtual public void displayData(){	//For Overriding we have to use virtual before the access modifier.
        System.debug('Name : '+personName);
        System.debug('Age : '+personAge);
        System.debug('Gender : '+personGender);
    }
    
}