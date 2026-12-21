@isTest
class CalculatorTestClass {

    @isTest
    public static void testAdd(){
        System.assertEquals(30 ,Calculator.add(10, 20));
    }
    
    @isTest
    public static void testSub(){
        System.assertEquals(-10 ,Calculator.sub(10, 20), 'Check the business logic');
    }
}