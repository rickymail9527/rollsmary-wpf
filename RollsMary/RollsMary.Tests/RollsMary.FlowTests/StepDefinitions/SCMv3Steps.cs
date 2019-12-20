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

        [Given(@"do DataCompare of Scm")]
        public void GivenDoDataCompareOfScm() {
            bool pass = _flowTest.stepDataCompare();
            Assert.IsTrue(pass, "DataCompare: it is OK?");
        }

        [Given(@"do SetTestFlowTranDel of Scm")]
        public void GivenDoSetTestFlowTranDelOfScm() {
            bool pass = _flowTest.stepFinish();
            Assert.IsTrue(pass, "Finish: it is OK?");
        }

        [Given(@"do NewTelebetCustomer")]
        public void GivenDoNewTelebetCustomer() {
            bool pass = _flowTest.stepNewTelebetCustomer();
            Assert.IsTrue(pass, "stepNewTelebetCustomer: it is OK?");
        }

        [Given(@"do EditCustPoint")]
        public void GivenDoEditCustPoint() {
            bool pass = _flowTest.stepEditCustPoint();
            Assert.IsTrue(pass, "stepEditCustPoint: it is OK?");
        }

        [Given(@"do SetCustomerLoginPw")]
        public void GivenDoSetCustomerLoginPw() {
            bool pass = _flowTest.stepSetCustomerLoginPw();
            Assert.IsTrue(pass, "stepSetCustomerLoginPw: it is OK?");
        }

        [Given(@"do TelebetFundInRequest")]
        public void GivenDoTelebetFundInRequest() {
            bool pass = _flowTest.stepTelebetFundInRequest();
            Assert.IsTrue(pass, "stepTelebetFundInRequest: it is OK?");
        }

        [Given(@"do TeleBetApprovalFundInComplete")]
        public void GivenDoTeleBetApprovalFundInComplete() {
            bool pass = _flowTest.stepTeleBetApprovalFundInComplete();
            Assert.IsTrue(pass, "stepTeleBetApprovalFundInComplete: it is OK?");
        }

        [Given(@"do SyncGameHistory")]
        public void GivenDoSyncGameHistory() {
            bool pass = _flowTest.stepSyncGameHistory();
            Assert.IsTrue(pass, "stepSyncGameHistory: it is OK?");
        }

        [Given(@"do TelebetExit")]
        public void GivenDoTelebetExit() {
            bool pass = _flowTest.stepTelebetExit();
            Assert.IsTrue(pass, "stepTelebetExit: it is OK?");
        }

        [Given(@"do SetProcessTelebetWalletTran")]
        public void GivenDoSetProcessTelebetWalletTran() {
            bool pass = _flowTest.stepSetProcessTelebetWalletTran();
            Assert.IsTrue(pass, "stepSetProcessTelebetWalletTran: it is OK?");
        }

        [Given(@"do SetProcessTelebetWalletTranUpdate")]
        public void GivenDoSetProcessTelebetWalletTranUpdate() {
            bool pass = _flowTest.stepSetProcessTelebetWalletTranUpdate();
            Assert.IsTrue(pass, "stepSetProcessTelebetWalletTranUpdate: it is OK?");
        }

        [Given(@"do telebetAssignPoint")]
        public void GivenDoTelebetAssignPoint() {
            bool pass = _flowTest.stepTelebetAssignPoint();
            Assert.IsTrue(pass, "stepTelebetAssignPoint: it is OK?");
        }

        [Given(@"do telebetFundInFromEasyBet")]
        public void GivenDoTelebetFundInFromEasyBet() {
            bool pass = _flowTest.stepTelebetFundInFromEasyBet();
            Assert.IsTrue(pass, "stepTelebetFundInFromEasyBet: it is OK?");
        }

        [Given(@"do syncGameHistoryOther")]
        public void GivenDoSyncGameHistoryOther() {
            bool pass = _flowTest.stepSyncGameHistoryOther();
            Assert.IsTrue(pass, "stepSyncGameHistoryOther: it is OK?");
        }

        [Given(@"do syncGameHistoryOnBet")]
        public void GivenDoSyncGameHistoryOnBet() {
            bool pass = _flowTest.stepSyncGameHistoryOnBet();
            Assert.IsTrue(pass, "stepSyncGameHistoryOnBet: it is OK?");
        }

        [Given(@"do SetTelebetWalletCashout")]
        public void GivenDoSetTelebetWalletCashout() {
            bool pass = _flowTest.stepSetTelebetWalletCashout();
            Assert.IsTrue(pass, "stepSetTelebetWalletCashout: it is OK?");
        }

        [Given(@"do SetPropsChipTran")]
        public void GivenDoSetPropsChipTran() {
            bool pass = _flowTest.stepSetPropsChipTran();
            Assert.IsTrue(pass, "stepSetPropsChipTran: it is OK?");
        }

        [Given(@"do SetPropsChipTranUpdate")]
        public void GivenDoSetPropsChipTranUpdate() {
            bool pass = _flowTest.stepSetPropsChipTranUpdate();
            Assert.IsTrue(pass, "stepSetPropsChipTranUpdate: it is OK?");
        }

        [Given(@"do ERollTranRecordInsertXML")]
        public void GivenDoERollTranRecordInsertXML() {
            bool pass = _flowTest.stepERollTranRecordInsertXML();
            Assert.IsTrue(pass, "stepERollTranRecordInsertXML: it is OK?");
        }

        [Given(@"do SetAgentFollowForMDClient")]
        public void GivenDoSetAgentFollowForMDClient() {
            bool pass = _flowTest.stepSetAgentFollowForMDClient();
            Assert.IsTrue(pass, "stepSetAgentFollowForMDClient: it is OK?");
        }

        [Given(@"do PropsChipFundIn")]
        public void GivenDoPropsChipFundIn() {
            bool pass = _flowTest.stepPropsChipFundIn();
            Assert.IsTrue(pass, "stepPropsChipFundIn: it is OK?");
        }

        [Given(@"do EasybetFundInRequest")]
        public void GivenDoEasybetFundInRequest() {
            bool pass = _flowTest.stepEasybetFundInRequest();
            Assert.IsTrue(pass, "stepEasybetFundInRequest: it is OK?");
        }

        [Given(@"do SetTransferCentreMember")]
        public void GivenDoSetTransferCentreMember() {
            bool pass = _flowTest.stepSetTransferCentreMember();
            Assert.IsTrue(pass, "stepSetTransferCentreMember: it is OK?");
        }

        [Given(@"do SetTransferCentre of Scm")]
        public void GivenDoSetTransferCentreOfScm() {
            bool pass = _flowTest.stepSetTransferCentre();
            Assert.IsTrue(pass, "stepSetTransferCentre: it is OK?");
        }

        [Given(@"do SetCustomerFundInWalletEasyBet Start")]
        public void GivenDoSetCustomerFundInWalletEasyBetStart() {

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

        [Given(@"do SyncGameHistory Alter")]
        public void GivenDoSyncGameHistoryAlter() {
            bool pass = _flowTest.stepSyncGameHistory();
            Assert.IsTrue(pass, "stepSyncGameHistory: it is OK?");
        }

        [Given(@"do syncGameHistoryOnBet Alter")]
        public void GivenDoSyncGameHistoryOnBetAlter() {
            bool pass = _flowTest.stepSyncGameHistoryOnBet();
            Assert.IsTrue(pass, "stepSyncGameHistoryOnBet: it is OK?");
        }

        [Given(@"do TelebetExit Alter")]
        public void GivenDoTelebetExitAlter() {
            bool pass = _flowTest.stepTelebetExit();
            Assert.IsTrue(pass, "stepTelebetExit: it is OK?");
        }

        [Given(@"do SetTelebetWalletCashout Alter")]
        public void GivenDoSetTelebetWalletCashoutAlter() {

            bool pass = true;

            if (pass) {
                pass = _flowTest.stepSetTelebetWalletCashout();
                Assert.IsTrue(pass, "stepSetTelebetWalletCashout: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepDataCompare();
                Assert.IsTrue(pass, "DataCompare: it is OK?");
            }

            if (pass) {
                pass = _flowTest.stepFinish();
                Assert.IsTrue(pass, "Finish: it is OK?");
            }

        }


    }
}
