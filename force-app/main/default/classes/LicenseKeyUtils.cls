// LicenseKeyUtils.cls
public with sharing class LicenseKeyUtils implements ILicenseKeyUtils {
    // Canonical payload builder: ORGID|MAXUSERS|STARTDATE|ENDDATE
    public static String buildPayload(String orgId, Decimal maxUsers, Date startDate, Date endDate) {
        if (orgId == null) orgId = '';
        String sMax = (maxUsers == null) ? '0' : String.valueOf(maxUsers);
        String sStart = (startDate == null) ? '' : String.valueOf(startDate.year()) + '-' + String.valueOf(startDate.month()) + '-' + String.valueOf(startDate.day()) ;
        String sEnd = (endDate == null) ? '' : String.valueOf(endDate.year()) + '-' + String.valueOf(endDate.month()) + '-' + String.valueOf(endDate.day());
        return orgId + '|' + sMax + '|' + sStart + '|' + sEnd;
    }

    // HMAC-SHA256(payload, secret) -> Base64
    public static String sign(String payload) {
        String secret = LicenseConfig.getSecret();
        Blob key = Blob.valueOf(secret);
        Blob data = Blob.valueOf(payload);
        Blob mac = Crypto.generateMac('HmacSHA256', data, key);
        return EncodingUtil.base64Encode(mac);
    }

    // Helper: encode activation token (payload + '.' + signature)
    public static String encodeActivation(String payload, String signature) {
        String payload64 = EncodingUtil.base64Encode(Blob.valueOf(payload));
        return payload64 + '.' + signature;
    }

    // Helper: decode activation token -> Map with keys payload,signature
    public static Map<String,String> decodeActivation(String activationKey) {
        Map<String,String> out = new Map<String,String>();
        List<String> parts = activationKey == null ? new List<String>() : activationKey.split('\\.');
        if (parts.size() != 2) return out;
        String payload = EncodingUtil.base64Decode(parts[0]).toString();
        String signature = parts[1];
        out.put('payload', payload);
        out.put('signature', signature);
        return out;
    }
}