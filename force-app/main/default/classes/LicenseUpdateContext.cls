public class LicenseUpdateContext {
    public static Boolean bypass = false;
    public static void enableBypass() { bypass = true; }
    public static void disableBypass() { bypass = false; }
    public static Boolean isBypass() { return bypass == true; }
}