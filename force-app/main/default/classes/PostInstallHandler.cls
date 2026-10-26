global class PostInstallHandler implements InstallHandler {

    global void onInstall(InstallContext context) {
        LicenseValidationScheduler.scheduleJob();
    }
}