public class LicenseKeyUtilsProvider implements ILicenseKeyUtils {
    public String buildPayload(String orgId, Decimal maxUsers, Date startD, Date endD) {
        return LicenseKeyUtils.buildPayload(orgId, maxUsers, startD, endD);
    }
    public String sign(String payload) {
        return LicenseKeyUtils.sign(payload);
    }
}