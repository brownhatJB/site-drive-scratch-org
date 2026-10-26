public interface ILicenseKeyUtils {
    String buildPayload(String orgId, Decimal maxUsers, Date startD, Date endD);
    String sign(String payload);
}