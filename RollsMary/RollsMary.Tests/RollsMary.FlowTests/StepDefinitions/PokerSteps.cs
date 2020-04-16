using NUnit.Framework;
using TechTalk.SpecFlow;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class PokerSteps {

        private Data.FlowTests.PokerFlowTests _flowTest = null;
        private bool _isPass = false;

        [Given(@"\[POKER] get steps from feature Poker of processGrp '(.*)'")]
        public void GivenGetStepsFromFeaturePokerOfProcessGrp(string pProcessGrp) {
            _flowTest = new Data.FlowTests.PokerFlowTests();
            _flowTest.Setup();
            _isPass = _flowTest.stepStart(pProcessGrp, true);
            Assert.IsTrue(_isPass, "stepStart: it is OK?");
        }

        [Given(@"\[POKER] fund in poker (.*) and send sms")]
        public void GivenFundInAndPrepareSendSMS(int pFundinAmt) {

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessPokerAddCapitalRequest();
                Assert.IsTrue(_isPass, "stepSetProcessPokerAddCapitalRequest: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepGetPokerTranCentreRequest();
                Assert.IsTrue(_isPass, "stepGetPokerTranCentreRequest: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetPokerTranCentreApproval();
                Assert.IsTrue(_isPass, "stepSetPokerTranCentreApproval: it is OK?");
            }

        }

        [Then(@"\[POKER] agent check-in poker with caption (.*)")]
        public void ThenAgentSetProcessPokerTranOf(int pCaptionAmt) {

            if (_isPass) {
                _isPass = _flowTest.stepGetPokerTranLst();
                Assert.IsTrue(_isPass, "stepGetPokerTranLst: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepGetPokerTranAgentLst();
                Assert.IsTrue(_isPass, "stepGetPokerTranAgentLst: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessPokerTranAgent(8);
                Assert.IsTrue(_isPass, "stepSetProcessPokerTranAgent: it is OK : 8 ?");
            }
        }

        [Then(@"\[POKER] rolling (.*) at cage and send sms \(step (.*), (.*), (.*)\)")]
        public void ThenSetRollingStep(int pRollingAmt, int pStep1, int pStep2, int pStep3) {

            if (_isPass) {
                _isPass = _flowTest.stepSetRollingV2(pStep1);
                Assert.IsTrue(_isPass, "stepSetRollingV2: it is OK : " + pStep1 + " ?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepGetRollTranDtl_ByGuid(pStep2);
                Assert.IsTrue(_isPass, "stepGetRollTranDtl_ByGuid: it is OK : " + pStep2 + " ?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferSMS(pStep3);
                Assert.IsTrue(_isPass, "stepSetTransferSMS: it is OK : " + pStep3 + " ?");
            }

        }

        [Then(@"\[POKER] fund out poker chip (.*) at cage and send sms")]
        public void ThenSetRollingCentrePoker(int pFundoutAmt) {

            if (_isPass) {
                _isPass = _flowTest.stepSetRollingCentrePoker();
                Assert.IsTrue(_isPass, "stepSetRollingCentrePoker: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepGetRollTranDtl_ByGuid(18);
                Assert.IsTrue(_isPass, "stepGetRollTranDtl_ByGuid: it is OK : 18 ?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferSMS(19);
                Assert.IsTrue(_isPass, "stepSetTransferSMS: it is OK : 19 ?");
            }

        }

        [Then(@"\[POKER] leave at cage and exchange chip (.*)")]
        public void ThenSetRollingCentreExchange(int pExchangeAmt) {

            if (_isPass) {
                _isPass = _flowTest.stepSetRollingCentreExchange();
                Assert.IsTrue(_isPass, "stepSetRollingCentreExchange: it is OK?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepGetRollTranDtl_ByGuid(18);
                Assert.IsTrue(_isPass, "stepGetRollTranDtl_ByGuid: it is OK : 18 ?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferSMS(19);
                Assert.IsTrue(_isPass, "stepSetTransferSMS: it is OK : 19 ?");
            }

        }

        [Then(@"\[POKER] agent check-out poker and leave")]
        public void ThenAgentSetProcessPokerTranOf_Leave() {

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessPokerTranAgent(25);
                Assert.IsTrue(_isPass, "stepSetProcessPokerTranAgent: it is OK : 25 ?");
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessPokerTranAgent(26);
                Assert.IsTrue(_isPass, "stepSetProcessPokerTranAgent: it is OK : 26 ?");
            }

        }

        [Then(@"\[POKER] end process")]
        public void ThenEndProcess() {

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
