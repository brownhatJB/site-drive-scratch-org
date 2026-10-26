global with sharing class LicenseValidationScheduler {

    private static final String JOB_NAME =
        'License Validation – Every 5 Minutes';
    private static final String CRON_EXP = '0 5 * * * ?';

    global static void scheduleJob() {

        // Prevent duplicates in subscriber org
        for (CronTrigger ct : [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name = :JOB_NAME
        ]) {
            System.abortJob(ct.Id);
        }

        System.schedule(
            JOB_NAME,
            CRON_EXP,
            new LicenseValidationJob()
        );
    }
    
    public static void ensureJobScheduled(){
        Boolean jobExist = [SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.Name = :JOB_NAME] > 0;
        
        if(!jobExist){
            scheduleJob();
        }
    }
}