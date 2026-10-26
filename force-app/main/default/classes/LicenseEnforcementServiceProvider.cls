public class LicenseEnforcementServiceProvider implements ILicenseEnforcementService {
    public Set<Id> getLicensedUsers() {
        return LicenseEnforcementService.getLicensedUsers();
    }
}