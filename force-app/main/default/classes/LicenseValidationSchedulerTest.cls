/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
private class LicenseValidationSchedulerTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    // Helper: remove any existing jobs
    private static void cleanupJobs() {
        for (CronTrigger ct : [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name =
                'License Validation – Every 5 Minutes'
        ]) {
            System.abortJob(ct.Id);
        }
    }

    @IsTest
    static void testScheduleJobCreatesSingleJob() {

        cleanupJobs();

        Test.startTest();
        LicenseValidationScheduler.scheduleJob();
        Test.stopTest();

        Integer jobCount = [
            SELECT COUNT()
            FROM CronTrigger
            WHERE CronJobDetail.Name =
                'License Validation – Every 5 Minutes'
        ];

        System.assertEquals(
            1,
            jobCount,
            'scheduleJob should create exactly one job'
        );
    }

    @IsTest
    static void testEnsureJobScheduledCreatesWhenMissing() {

        cleanupJobs();

        Test.startTest();
        LicenseValidationScheduler.ensureJobScheduled();
        Test.stopTest();

        Integer jobCount = [
            SELECT COUNT()
            FROM CronTrigger
            WHERE CronJobDetail.Name =
                'License Validation – Every 5 Minutes'
        ];

        System.assertEquals(
            1,
            jobCount,
            'ensureJobScheduled should create job if none exists'
        );
    }
}