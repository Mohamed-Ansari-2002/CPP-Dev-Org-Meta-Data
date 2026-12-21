//Request Wrapper - Input from Flow/Agentforce
public class EligibilityRequest {
    
    @InvocableVariable(required=true)
    public String applicantEmail;
    
    @InvocableVariable(required=true)
    public Decimal income;  // Annual income (Currency field)
    
    @InvocableVariable
    public Decimal existingDebt;  // Monthly existing debt
    
    @InvocableVariable
    public Integer creditScore;
    
    @InvocableVariable(required=true)
    public String loanCategory;  // "Personal Loan", "Home Loan", etc.
    
    @InvocableVariable(required=true)
    public Decimal proposedAmount;
}