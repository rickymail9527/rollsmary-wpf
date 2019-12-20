using NUnit.Framework;
using TechTalk.SpecFlow;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class PokerSteps {

        private Data.FlowTests.PokerFlowTests _flowTest = null;

        [Given(@"get steps from feature Poker of processGrp '(.*)'")]
        public void GivenGetStepsFromFeaturePokerOfProcessGrp(string p0) {
            _flowTest = new Data.FlowTests.PokerFlowTests();
            _flowTest.Setup();
            bool pass = _flowTest.stepStart(p0, true);
            Assert.IsTrue(pass, "stepStart: it is OK?");
        }

        [Given(@"do DataCompare of Poker")]
        public void GivenDoDataCompareOfPoker() {
            bool pass = _flowTest.stepDataCompare();
            Assert.IsTrue(pass, "stepDataCompare: it is OK?");
        }

        [Given(@"do SetTestFlowTranDel of Poker")]
        public void GivenDoSetTestFlowTranDelOfPoker() {
            bool pass = _flowTest.stepFinish();
            Assert.IsTrue(pass, "stepFinish: it is OK?");
        }

        [Given(@"do SetProcessPokerAddCapitalRequest")]
        public void GivenDoSetProcessPokerAddCapitalRequest() {
            bool pass = _flowTest.stepSetProcessPokerAddCapitalRequest();
            Assert.IsTrue(pass, "stepSetProcessPokerAddCapitalRequest: it is OK?");
        }

        [Given(@"do GetPokerTranCentreRequest")]
        public void GivenDoGetPokerTranCentreRequest() {
            bool pass = _flowTest.stepGetPokerTranCentreRequest();
            Assert.IsTrue(pass, "stepGetPokerTranCentreRequest: it is OK?");
        }

        [Given(@"do SetPokerTranCentreApproval")]
        public void GivenDoSetPokerTranCentreApproval() {
            bool pass = _flowTest.stepSetPokerTranCentreApproval();
            Assert.IsTrue(pass, "stepSetPokerTranCentreApproval: it is OK?");
        }

        [Given(@"do GetPokerTranLst")]
        public void GivenDoGetPokerTranLst() {
            bool pass = _flowTest.stepGetPokerTranLst();
            Assert.IsTrue(pass, "stepGetPokerTranLst: it is OK?");
        }

        [Given(@"do GetPokerTranAgentLst")]
        public void GivenDoGetPokerTranAgentLst() {
            bool pass = _flowTest.stepGetPokerTranAgentLst();
            Assert.IsTrue(pass, "stepGetPokerTranAgentLst: it is OK?");
        }

        [Given(@"do SetProcessPokerTranAgent by data of step (.*)")]
        public void GivenDoSetProcessPokerTranAgentByDataOfStep(int p0) {
            bool pass = _flowTest.stepSetProcessPokerTranAgent(p0);
            Assert.IsTrue(pass, "stepSetProcessPokerTranAgent: it is OK : " + p0 + " ?");
        }

        [Given(@"do SetRollingV2 by data of step (.*)")]
        public void GivenDoSetRollingV2ByDataOfStep(int p0) {
            bool pass = _flowTest.stepSetRollingV2(p0);
            Assert.IsTrue(pass, "stepSetRollingV2: it is OK : " + p0 + " ?");
        }

        [Given(@"do GetRollTranDtl_ByGuid by data of step (.*)")]
        public void GivenDoGetRollTranDtl_ByGuidByDataOfStep(int p0) {
            bool pass = _flowTest.stepGetRollTranDtl_ByGuid(p0);
            Assert.IsTrue(pass, "stepGetRollTranDtl_ByGuid: it is OK : " + p0 + " ?");
        }

        [Given(@"do SetTransferSMS by data of step (.*)")]
        public void GivenDoSetTransferSMSByDataOfStep(int p0) {
            bool pass = _flowTest.stepSetTransferSMS(p0);
            Assert.IsTrue(pass, "stepSetTransferSMS: it is OK : " + p0 + " ?");
        }

        [Given(@"do SetRollingCentrePoker")]
        public void GivenDoSetRollingCentrePoker() {
            bool pass = _flowTest.stepSetRollingCentrePoker();
            Assert.IsTrue(pass, "stepSetRollingCentrePoker: it is OK?");
        }

        [Given(@"do SetRollingCentreExchange")]
        public void GivenDoSetRollingCentreExchange() {
            bool pass = _flowTest.stepSetRollingCentreExchange();
            Assert.IsTrue(pass, "stepSetRollingCentreExchange: it is OK?");
        }

    }
}
