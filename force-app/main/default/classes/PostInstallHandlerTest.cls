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
public class PostInstallHandlerTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @IsTest
    static void testOnInstallSchedulesJob() {

        User u = getTestUser();

        System.runAs(u) {

        Test.startTest();

        PostInstallHandler handler = new PostInstallHandler();
        handler.onInstall(null);

        Test.stopTest();

        // Verify that the cron job was scheduled
        List<CronTrigger> jobs = [
            SELECT Id, CronJobDetail.Name
            FROM CronTrigger
            WHERE CronJobDetail.Name = 'License Validation – Every 5 Minutes'
        ];

        System.assertEquals(
            1,
            jobs.size(),
            'License Validation job should be scheduled after install'
        );
        }
    }
}