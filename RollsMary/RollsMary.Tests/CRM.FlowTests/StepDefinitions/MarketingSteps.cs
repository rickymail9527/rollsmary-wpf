using NUnit.Framework;
using System;
using TechTalk.SpecFlow;

namespace CRM.DataTests.StepDefinitions {
    [Binding]
    public class MarketingSteps {

        private Data.FlowTests.MarketingFlowTests _flowTest = null;

        [Given(@"get steps from feature marketing of processGrp '(.*)'")]
        public void GivenGetStepsFromFeatureMarketingOfProcessGrp(string p0) {
            _flowTest = new Data.FlowTests.MarketingFlowTests();
            _flowTest.Setup();
            bool pass = _flowTest.stepStart(p0, true);
            Assert.IsTrue(pass, "stepStart: it is OK?");
        }

        [Given(@"do DataCompare")]
        public void GivenDoDataCompare() {
            bool pass = _flowTest.stepDataCompare();
            Assert.IsTrue(pass, "stepDataCompare: it is OK?");
        }

        [Given(@"do SetTestFlowTranDel")]
        public void GivenDoSetTestFlowTranDel() {
            bool pass = _flowTest.stepFinish();
            Assert.IsTrue(pass, "stepFinish: it is OK?");
        }

        [Given(@"do SetCorpEvent with remark '(.*)'")]
        public void GivenDoSetCorpEvent(string p_remark) {
            bool pass = _flowTest.stepSetCorpEvent(p_remark);
            Assert.IsTrue(pass, "stepSetCorpEvent: it is OK?");
        }

    }
}
