using NUnit.Framework;
using TechTalk.SpecFlow;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class PokerSteps {

        private Data.FlowTests.PokerFlowTests _flowTest = null;

        [Given(@"\[POKER] get steps from feature Poker of processGrp '(.*)'")]
        public void GivenGetStepsFromFeaturePokerOfProcessGrp(string p0) {
            _flowTest = new Data.FlowTests.PokerFlowTests();
            _flowTest.Setup();
            bool pass = _flowTest.stepStart(p0, true);
            Assert.IsTrue(pass, "stepStart: it is OK?");
        }

        [Given(@"\[POKER] fund in (.*) and prepare send SMS")]
        public void GivenFundInAndPrepareSendSMS(int p0) {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetProcessPokerAddCapitalRequest();
                Assert.IsTrue(pass, "stepSetProcessPokerAddCapitalRequest: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepGetPokerTranCentreRequest();
                Assert.IsTrue(pass, "stepGetPokerTranCentreRequest: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetPokerTranCentreApproval();
                Assert.IsTrue(pass, "stepSetPokerTranCentreApproval: it is OK?");
            }

        }

        [Then(@"\[POKER] agent set process poker tran of (.*)")]
        public void ThenAgentSetProcessPokerTranOf(int p0) {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepGetPokerTranLst();
                Assert.IsTrue(pass, "stepGetPokerTranLst: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepGetPokerTranAgentLst();
                Assert.IsTrue(pass, "stepGetPokerTranAgentLst: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetProcessPokerTranAgent(8);
                Assert.IsTrue(pass, "stepSetProcessPokerTranAgent: it is OK : 8 ?");
            }

            if (pass) {
                pass = _flowTest.stepSetProcessPokerTranAgent(9);
                Assert.IsTrue(pass, "stepSetProcessPokerTranAgent: it is OK : 9 ?");
            }

            if (pass) {
                pass = _flowTest.stepSetProcessPokerTranAgent(10);
                Assert.IsTrue(pass, "stepSetProcessPokerTranAgent: it is OK : 10 ?");
            }

        }

        [Then(@"\[POKER] set rolling \(step (.*), (.*), (.*)\)")]
        public void ThenSetRollingStep(int p0, int p1, int p2) {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetRollingV2(p0);
                Assert.IsTrue(pass, "stepSetRollingV2: it is OK : " + p0 + " ?");
            }

            if (pass) {
                pass = _flowTest.stepGetRollTranDtl_ByGuid(p1);
                Assert.IsTrue(pass, "stepGetRollTranDtl_ByGuid: it is OK : " + p1 + " ?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferSMS(p2);
                Assert.IsTrue(pass, "stepSetTransferSMS: it is OK : " + p2 + " ?");
            }

        }

        [Then(@"\[POKER] set rolling centre poker")]
        public void ThenSetRollingCentrePoker() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetRollingCentrePoker();
                Assert.IsTrue(pass, "stepSetRollingCentrePoker: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepGetRollTranDtl_ByGuid(18);
                Assert.IsTrue(pass, "stepGetRollTranDtl_ByGuid: it is OK : 18 ?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferSMS(19);
                Assert.IsTrue(pass, "stepSetTransferSMS: it is OK : 19 ?");
            }

        }

        [Then(@"\[POKER] set rolling centre exchange")]
        public void ThenSetRollingCentreExchange() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetRollingCentreExchange();
                Assert.IsTrue(pass, "stepSetRollingCentreExchange: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepGetRollTranDtl_ByGuid(18);
                Assert.IsTrue(pass, "stepGetRollTranDtl_ByGuid: it is OK : 18 ?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferSMS(19);
                Assert.IsTrue(pass, "stepSetTransferSMS: it is OK : 19 ?");
            }

        }

        [Then(@"\[POKER] end process")]
        public void ThenEndProcess() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepDataCompare();
                Assert.IsTrue(pass, "stepDataCompare: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepFinish();
                Assert.IsTrue(pass, "stepFinish: it is OK?");
            }

        }

    }
}
