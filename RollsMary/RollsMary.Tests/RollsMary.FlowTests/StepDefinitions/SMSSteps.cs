using NUnit.Framework;
using TechTalk.SpecFlow;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class SMSSteps {

        private Data.FlowTests.SMSFlowTests _flowTest = null;

        [Given(@"\[SMS] get steps from feature Sms of processGrp '(.*)'")]
        public void GivenGetStepsFromFeatureSmsOfProcessGrp(string p0) {
            _flowTest = new Data.FlowTests.SMSFlowTests();
            _flowTest.Setup();
            bool pass = _flowTest.stepStart(p0, true);
            Assert.IsTrue(pass, "stepStart: it is OK?");
        }

        [Given(@"\[SMS] do DataCompare of Sms")]
        public void GivenDoDataCompareOfSms() {
            bool pass = _flowTest.stepDataCompare();
            Assert.IsTrue(pass, "stepDataCompare: it is OK?");
        }

        [Given(@"\[SMS] do SetTestFlowTranDel of Sms")]
        public void GivenDoSetTestFlowTranDelOfSms() {
            bool pass = _flowTest.stepFinish();
            Assert.IsTrue(pass, "stepFinish: it is OK?");
        }

        [Given(@"\[SMS] do SetAgentLock by data of step (.*)")]
        public void GivenDoSetAgentLockByDataOfStep(int p0) {
            bool pass = _flowTest.stepSetAgentLock(p0);
            Assert.IsTrue(pass, "stepSetAgentLock: it is OK : " + p0 + " ?");
        }

        [Given(@"\[SMS] do SetTransferCentre")]
        public void GivenDoSetTransferCentre() {
            bool pass = _flowTest.stepSetTransferCentre();
            Assert.IsTrue(pass, "stepSetTransferCentre: it is OK?");
        }

        [Given(@"\[SMS] do SetTransferSMS")]
        public void GivenDoSetTransferSMS() {
            bool pass = _flowTest.stepSetTransferSMS();
            Assert.IsTrue(pass, "stepSetTransferSMS: it is OK?");
        }

    }
}
