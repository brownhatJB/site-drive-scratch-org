global with sharing class PostInstallScript implements InstallHandler {
    global void onInstall(InstallContext context) {
        try {
            // Check if the job is already scheduled
            List<CronTrigger> jobs = [
                SELECT Id 
                FROM CronTrigger 
                WHERE CronJobDetail.Name = 'Daily License Validation'
            ];

            if (jobs.isEmpty()) {
                // Run every day at 2 AM org time
                String cron = '0 0 2 * * ?';
                System.schedule('Daily License Validation', cron, new LicenseValidationJob());
                System.debug('✅ Daily License Validation scheduled at 2 AM');
            } else {
                System.debug('ℹ️ License Validation Scheduler already exists, skipping');
            }
        } catch (Exception e) {
            System.debug('⚠️ Failed to schedule License Validation job: ' + e.getMessage());
        }
    }
}