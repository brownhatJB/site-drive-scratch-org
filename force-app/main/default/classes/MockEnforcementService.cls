@IsTest
public class MockEnforcementService implements ILicenseEnforcementService {
    public Set<Id> getLicensedUsers() {
        return new Set<Id>{ UserInfo.getUserId() }; // Always 1 user for tests
    }
}