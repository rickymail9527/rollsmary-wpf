using NUnit.Framework;
using TechTalk.SpecFlow;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class SCMv3Steps {

        private Data.FlowTests.SCMv3FlowTests _flowTest = null;

        [Given(@"get steps from feature Scm of processGrp '(.*)'")]
        public void GivenGetStepsFromFeatureScmOfProcessGrp(string p0) {
            _flowTest = new Data.FlowTests.SCMv3FlowTests();
            _flowTest.Setup();
            bool pass = _flowTest.stepStart(p0, true);
            Assert.IsTrue(pass, "Setup: it is OK?");
        }

        [Then(@"gunner bets (.*) at player, then client loses all \(easy bet\)")]
        public void ThenGunnerBetsAtPlayerThenClientLosesAllEasyBet(int p0) {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSyncGameHistory();
                Assert.IsTrue(pass, "stepSyncGameHistory: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSyncGameHistoryOnBet();
                Assert.IsTrue(pass, "stepSyncGameHistoryOnBet: it is OK?");
            }
        }

        [Then(@"gunner bets (.*) at player, then client loses all")]
        public void ThenGunnerBetsAtPlayerThenClientLosesAll(int p0) {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSyncGameHistory();
                Assert.IsTrue(pass, "stepSyncGameHistory: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepTelebetFundInFromEasyBet();
                Assert.IsTrue(pass, "stepTelebetFundInFromEasyBet: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSyncGameHistoryOther();
                Assert.IsTrue(pass, "stepSyncGameHistoryOther: it is OK?");
            }


            if (pass) {
                pass = _flowTest.stepSyncGameHistoryOnBet();
                Assert.IsTrue(pass, "stepSyncGameHistoryOnBet: it is OK?");
            }

        }

        [Given(@"A new Telebet Customer")]
        public void GivenANewTelebetCustomer() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepNewTelebetCustomer();
                Assert.IsTrue(pass, "stepNewTelebetCustomer: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetCustomerLoginPw();
                Assert.IsTrue(pass, "stepSetCustomerLoginPw: it is OK?");
            }

        }

        [Given(@"A new Telebet Customer with assign credit (.*)")]
        public void GivenANewTelebetCustomerWithAssignCredit(int p0) {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepNewTelebetCustomer();
                Assert.IsTrue(pass, "stepNewTelebetCustomer: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetCustomerLoginPw();
                Assert.IsTrue(pass, "stepSetCustomerLoginPw: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepEditCustPointWithAmount(p0);
                Assert.IsTrue(pass, "stepEditCustPointOfValue: it is OK?");
            }

        }

        [Then(@"customer leave")]
        public void ThenCustomerLeave() {

            bool pass = true;

            if (pass) {
                pass = _flowTest.stepTelebetExit();
                Assert.IsTrue(pass, "stepTelebetExit: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepDataCompare();
                Assert.IsTrue(pass, "stepDataCompare: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepFinish();
                Assert.IsTrue(pass, "stepFinish: it is OK?");
            }

        }

        [Then(@"customer cashout and leave")]
        public void ThenCustomerCashoutAndLeave() {

            bool pass = true;

            if (pass) {
                pass = _flowTest.stepTelebetExit();
                Assert.IsTrue(pass, "stepTelebetExit: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetTelebetWalletCashout();
                Assert.IsTrue(pass, "stepSetTelebetWalletCashout: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepDataCompare();
                Assert.IsTrue(pass, "stepDataCompare: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepFinish();
                Assert.IsTrue(pass, "stepFinish: it is OK?");
            }

        }

        [Then(@"withdrawal from local")]
        public void ThenWithdrawalFromLocal() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetProcessTelebetWalletTran();
                Assert.IsTrue(pass, "stepSetProcessTelebetWalletTran: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferCentre();
                Assert.IsTrue(pass, "stepSetTransferCentre: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetProcessTelebetWalletTranUpdate();
                Assert.IsTrue(pass, "stepSetProcessTelebetWalletTranUpdate: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepTelebetAssignPoint();
                Assert.IsTrue(pass, "stepTelebetAssignPoint: it is OK?");
            }

        }

        [Then(@"fund in with no wallet")]
        public void ThenFundInWithNoWallet() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepTelebetFundInRequest();
                Assert.IsTrue(pass, "stepTelebetFundInRequest: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferCentre();
                Assert.IsTrue(pass, "stepSetTransferCentre: it is OK?");
            }

        }

        [Then(@"fund in with no wallet \(easy bet\)")]
        public void ThenFundInWithNoWalletEasyBet() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetPropsChipTran();
                Assert.IsTrue(pass, "stepSetPropsChipTran: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferCentre();
                Assert.IsTrue(pass, "stepSetTransferCentre: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetPropsChipTranUpdate();
                Assert.IsTrue(pass, "stepSetPropsChipTranUpdate: it is OK?");
            }


        }

        [Then(@"fund in approvalled")]
        public void ThenFundInApprovalled() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepTeleBetApprovalFundInComplete();
                Assert.IsTrue(pass, "stepTeleBetApprovalFundInComplete: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSyncGameHistory();
                Assert.IsTrue(pass, "stepSyncGameHistory: it is OK?");
            }

        }

        [Then(@"fund in approvalled \(easy bet\)")]
        public void ThenFundInApprovalledEasyBet() {
            bool pass = true;

            if (pass) {
                pass = _flowTest.stepERollTranRecordInsertXML();
                Assert.IsTrue(pass, "stepERollTranRecordInsertXML: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetAgentFollowForMDClient();
                Assert.IsTrue(pass, "stepSetAgentFollowForMDClient: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepPropsChipFundIn();
                Assert.IsTrue(pass, "stepPropsChipFundIn: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepEasybetFundInRequest();
                Assert.IsTrue(pass, "stepEasybetFundInRequest: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetProcessTelebetWalletTran();
                Assert.IsTrue(pass, "stepSetProcessTelebetWalletTran: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSetTransferCentreMember();
                Assert.IsTrue(pass, "stepSetTransferCentreMember: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepTeleBetApprovalFundInComplete();
                Assert.IsTrue(pass, "stepTeleBetApprovalFundInComplete: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepSyncGameHistory();
                Assert.IsTrue(pass, "stepSyncGameHistory: it is OK?");
            }

        }

    }
}
