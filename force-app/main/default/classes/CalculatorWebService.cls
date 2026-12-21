global class CalculatorWebService {
    //SOAP Based WebServices

    webservice static Integer add(Integer a, Integer b){
        return a + b;
    }
    
    webservice static Integer sub(Integer a, Integer b){
        return a - b;
    }
    
    webservice static Integer mul(Integer a, Integer b){
        return a * b;
    }
    
    public static Integer div(Integer a, Integer b){
        return a / b;
    }
}