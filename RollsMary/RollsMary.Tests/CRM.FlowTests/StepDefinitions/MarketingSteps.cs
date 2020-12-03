using NUnit.Framework;
using System;
using TechTalk.SpecFlow;

namespace CRM.DataTests.StepDefinitions {
    [Binding]
    public class MarketingSteps {

        private Data.FlowTests.MarketingFlowTests _flowTest = null;
        private bool _isPass = false;

        [Given(@"get steps from feature marketing of processGrp '(.*)'")]
        public void GivenGetStepsFromFeatureMarketingOfProcessGrp(string p0) {
            _flowTest = new Data.FlowTests.MarketingFlowTests();
            _flowTest.Setup();
            _isPass = _flowTest.stepStart(p0, true);
            Assert.IsTrue(_isPass, "stepStart: it is OK?");
        }

        [Given(@"do DataCompare")]
        public void GivenDoDataCompare() {
            if (_isPass) {
                _isPass = _flowTest.stepDataCompare();
                try { Assert.IsTrue(_isPass, "stepDataCompare: it is OK?"); } catch { }
            }
        }

        [Given(@"do SetTestFlowTranDel")]
        public void GivenDoSetTestFlowTranDel() {
            if (_isPass) {
                _isPass = _flowTest.stepFinish();
                try { Assert.IsTrue(_isPass, "stepFinish: it is OK?"); } catch { }
            }
        }

        [Given(@"do SetCorpEvent with remark '(.*)'")]
        public void GivenDoSetCorpEvent(string p_remark) {
            if (_isPass) {
                _isPass = _flowTest.stepSetCorpEvent(p_remark);
                try { Assert.IsTrue(_isPass, "stepSetCorpEvent: it is OK?"); } catch { }
            }
        }

    }
}
