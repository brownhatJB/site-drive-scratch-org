@IsTest
public class MockLicenseKeyUtils implements ILicenseKeyUtils {
    public String buildPayload(String orgId, Decimal maxUsers, Date startD, Date endD) {
        return orgId + '-' + maxUsers + '-' + startD + '-' + endD;
    }

    public String sign(String payload) {
        return 'TEST_SIGNATURE';
    }
}