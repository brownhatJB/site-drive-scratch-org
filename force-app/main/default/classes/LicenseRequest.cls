public with sharing class LicenseRequest {
    @AuraEnabled public String OrgId { get; set; }
    @AuraEnabled public Integer LicensedUsers { get; set; }
    @AuraEnabled public Date StartDate { get; set; }
    @AuraEnabled public Date EndDate { get; set; }
    @AuraEnabled public Boolean UpdateExisting { get; set; } // true => update existing license for OrgId

    public LicenseRequest() {}

    public LicenseRequest(String orgId, Integer users, Date startDt, Date endDt, Boolean updateExisting) {
        this.OrgId = orgId;
        this.LicensedUsers = users;
        this.StartDate = startDt;
        this.EndDate = endDt;
        this.UpdateExisting = updateExisting;
    }
}