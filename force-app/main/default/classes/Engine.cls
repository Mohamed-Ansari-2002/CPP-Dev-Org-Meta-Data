virtual public class Engine {

    Integer cc;
    String engineType;
    
    public void setData(Integer cc, String engineType){
        this.cc = cc;
        this.engineType = engineType;
    }
    
    virtual public void displayData(){
        System.debug('Engine CC: '+ cc);
        System.debug('Engine Type: '+ engineType);
    }
}