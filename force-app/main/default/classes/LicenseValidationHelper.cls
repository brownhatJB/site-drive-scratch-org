public with sharing class LicenseValidationHelper {

    // Centralized validator call
    public static void enforceValidLicense() {
        LicenseFacade.LicenseResult res = LicenseFacade.validate(false);
        if (!res.isValid) {
            // Friendly message only
            throw new LicenseException(res.message);
        }
    }
}