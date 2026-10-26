global with sharing class LicenseValidationJob implements Schedulable {
    global void execute(SchedulableContext sc) {
			 LicenseFacade.LicenseResult res = LicenseFacade.validate(true); // Force check nightly
    			if (!res.isValid) {
        			LicenseConfig.notifyAdmin(res.message);
    			}
        
    }
}