// Response Wrapper - Output to Flow/Agentforce
public class EligibilityResponse {

    @InvocableVariable
    public Boolean isEligible;
    
    @InvocableVariable
    public Decimal eligibilityScore;  // 0-100
    
    @InvocableVariable
    public Decimal maxLoanAmount;
    
    @InvocableVariable
    public String message;
    
    @InvocableVariable
    public String reasons;
}