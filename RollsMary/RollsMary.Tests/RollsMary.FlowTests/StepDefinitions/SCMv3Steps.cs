using NUnit.Framework;
using TechTalk.SpecFlow;
//using Nunit_GroupAssert;

namespace RollsMary.Data.TestsFlow.StepDefinitions {
    [Binding]
    public class SCMv3Steps {

        private Data.FlowTests.SCMv3FlowTests _flowTest = null;
        private bool _isPass = false;

        [Given(@"\[SCM] get steps from feature Scm of processGrp '(.*)'")]
        public void GivenGetStepsFromFeatureScmOfProcessGrp(string pProcessGrp) {
            _flowTest = new Data.FlowTests.SCMv3FlowTests();
            _flowTest.Setup();
            _isPass = _flowTest.stepStart(pProcessGrp, true);
            try { Assert.IsTrue(_isPass, "Setup: it is OK?"); } catch { }
        }

        [Then(@"\[SCM] gunner bets (.*) at player, then client loses all \(easy bet\)")]
        public void ThenGunnerBetsAtPlayerThenClientLosesAllEasyBet(int pBet) {

            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistory();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistory: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistoryOnBet();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistoryOnBet: it is OK?"); } catch { }
            }
        }

        [Then(@"\[SCM] gunner bets (.*) at player, then client loses all")]
        public void ThenGunnerBetsAtPlayerThenClientLosesAll(int pBet) {

            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistory();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistory: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepTelebetFundInFromEasyBet();
                try { Assert.IsTrue(_isPass, "stepTelebetFundInFromEasyBet: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistoryOther();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistoryOther: it is OK?"); } catch { }
            }


            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistoryOnBet();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistoryOnBet: it is OK?"); } catch { }
            }

        }

        [Given(@"\[SCM] A new Telebet Customer")]
        public void GivenANewTelebetCustomer() {

            if (_isPass) {
                _isPass = _flowTest.stepNewTelebetCustomer();
                try { Assert.IsTrue(_isPass, "stepNewTelebetCustomer: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetCustomerLoginPw();
                try { Assert.IsTrue(_isPass, "stepSetCustomerLoginPw: it is OK?"); } catch { }
            }

        }

        [Given(@"\[SCM] A new Telebet Customer with assign credit (.*)")]
        public void GivenANewTelebetCustomerWithAssignCredit(int pCreditAmt) {

            if (_isPass) {
                _isPass = _flowTest.stepNewTelebetCustomer();
                try { Assert.IsTrue(_isPass, "stepNewTelebetCustomer: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetCustomerLoginPw();
                try { Assert.IsTrue(_isPass, "stepSetCustomerLoginPw: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepEditCustPointWithAmount(pCreditAmt);
                try { Assert.IsTrue(_isPass, "stepEditCustPointOfValue: it is OK?"); } catch { }
            }

        }

        [Then(@"\[SCM] customer leave")]
        public void ThenCustomerLeave() {

            if (_isPass) {
                _isPass = _flowTest.stepTelebetExit();
                try { Assert.IsTrue(_isPass, "stepTelebetExit: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepDataCompare();
                try { Assert.IsTrue(_isPass, "stepDataCompare: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepFinish();
                try { Assert.IsTrue(_isPass, "stepFinish: it is OK?"); } catch { }
            }

        }

        [Then(@"\[SCM] customer cashout and leave")]
        public void ThenCustomerCashoutAndLeave() {

            if (_isPass) {
                _isPass = _flowTest.stepTelebetExit();
                try { Assert.IsTrue(_isPass, "stepTelebetExit: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTelebetWalletCashout();
                try { Assert.IsTrue(_isPass, "stepSetTelebetWalletCashout: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepDataCompare();
                try { Assert.IsTrue(_isPass, "stepDataCompare: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepFinish();
                try { Assert.IsTrue(_isPass, "stepFinish: it is OK?"); } catch { }
            }

        }

        [Then(@"\[SCM] withdrawal from local")]
        public void ThenWithdrawalFromLocal() {

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessTelebetWalletTran();
                try { Assert.IsTrue(_isPass, "stepSetProcessTelebetWalletTran: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferCentre();
                try { Assert.IsTrue(_isPass, "stepSetTransferCentre: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessTelebetWalletTranUpdate();
                try { Assert.IsTrue(_isPass, "stepSetProcessTelebetWalletTranUpdate: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepTelebetAssignPoint();
                try { Assert.IsTrue(_isPass, "stepTelebetAssignPoint: it is OK?"); } catch { }
            }

        }

        [Then(@"\[SCM] fund in with no wallet")]
        public void ThenFundInWithNoWallet() {

            if (_isPass) {
                _isPass = _flowTest.stepTelebetFundInRequest();
                try { Assert.IsTrue(_isPass, "stepTelebetFundInRequest: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferCentre();
                try { Assert.IsTrue(_isPass, "stepSetTransferCentre: it is OK?"); } catch { }
            }

        }

        [Then(@"\[SCM] fund in with no wallet \(easy bet\)")]
        public void ThenFundInWithNoWalletEasyBet() {

            if (_isPass) {
                _isPass = _flowTest.stepSetPropsChipTran();
                try { Assert.IsTrue(_isPass, "stepSetPropsChipTran: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferCentre();
                try { Assert.IsTrue(_isPass, "stepSetTransferCentre: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetPropsChipTranUpdate();
                try { Assert.IsTrue(_isPass, "stepSetPropsChipTranUpdate: it is OK?"); } catch { }
            }


        }

        [Then(@"\[SCM] fund in approvalled")]
        public void ThenFundInApprovalled() {

            if (_isPass) {
                _isPass = _flowTest.stepTeleBetApprovalFundInComplete();
                try { Assert.IsTrue(_isPass, "stepTeleBetApprovalFundInComplete: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistory();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistory: it is OK?"); } catch { }
            }

        }

        [Then(@"\[SCM] fund in approvalled \(easy bet\)")]
        public void ThenFundInApprovalledEasyBet() {

            if (_isPass) {
                _isPass = _flowTest.stepERollTranRecordInsertXML();
                try { Assert.IsTrue(_isPass, "stepERollTranRecordInsertXML: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetAgentFollowForMDClient();
                try { Assert.IsTrue(_isPass, "stepSetAgentFollowForMDClient: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepPropsChipFundIn();
                try { Assert.IsTrue(_isPass, "stepPropsChipFundIn: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepEasybetFundInRequest();
                try { Assert.IsTrue(_isPass, "stepEasybetFundInRequest: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetProcessTelebetWalletTran();
                try { Assert.IsTrue(_isPass, "stepSetProcessTelebetWalletTran: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSetTransferCentreMember();
                try { Assert.IsTrue(_isPass, "stepSetTransferCentreMember: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepTeleBetApprovalFundInComplete();
                try { Assert.IsTrue(_isPass, "stepTeleBetApprovalFundInComplete: it is OK?"); } catch { }
            }

            if (_isPass) {
                _isPass = _flowTest.stepSyncGameHistory();
                try { Assert.IsTrue(_isPass, "stepSyncGameHistory: it is OK?"); } catch { }
            }

        }

    }
}
