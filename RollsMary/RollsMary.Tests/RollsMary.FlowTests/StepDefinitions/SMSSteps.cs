using NUnit.Framework;
using TechTalk.SpecFlow;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class SMSSteps {

        private Data.FlowTests.SMSFlowTests _flowTest = null;
        private bool _isPass = false;

        [Given(@"\[SMS] get steps from feature Sms of processGrp '(.*)'")]
        public void GivenGetStepsFromFeatureSmsOfProcessGrp(string pProcessGrp) {
            _flowTest = new Data.FlowTests.SMSFlowTests();
            _flowTest.Setup();
            _isPass = _flowTest.stepStart(pProcessGrp, true);
            Assert.IsTrue(_isPass, "stepStart: it is OK?");
        }

        [Given(@"\[SMS] lock agent \(step (.*), (.*)\)")]
        public void GivenDoSetAgentLockByDataOfStep(int pStep1, int pStep2) {

            if (_isPass) {
                _isPass = _flowTest.stepSetAgentLock(pStep1);
                Assert.IsTrue(_isPass, "stepSetAgentLock: it is OK : " + pStep1 + " ?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetAgentLock(pStep2);
                Assert.IsTrue(_isPass, "stepSetAgentLock: it is OK : " + pStep2 + " ?");
            }
        }

        [Given(@"\[SMS] agent loan marker and send sms")]
        public void GivenDoSetTransferCentre() {
            if (_isPass) {
                _isPass = _flowTest.stepSetTransferCentre();
                Assert.IsTrue(_isPass, "stepSetTransferCentre: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferSMS();
                Assert.IsTrue(_isPass, "stepSetTransferSMS: it is OK?");
            }
        }

        [Given(@"\[SMS] finish")]
        public void GivenDoDataCompareOfSms() {
            if (_isPass) {
                _isPass = _flowTest.stepDataCompare();
                Assert.IsTrue(_isPass, "stepDataCompare: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepFinish();
                Assert.IsTrue(_isPass, "stepFinish: it is OK?");
            }
        }
    }
}
