
using Newtonsoft.Json;
using NUnit.Framework;
using System.Collections.Generic;
using System.Linq;

using RollsMary.Data.FlowTests;
using RollsMary.Share.Global.Constants;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;

using CRM.Data.DataContext.MarketingDataContext;
using Crm.Data.FlowTests.Models;
using CRM.Data.RequestModels.Marketing;

using MarketingInfo = CRM.Data.Infos.Marketing.MarketingInfo;

namespace CRM.Data.FlowTests {

    [TestFixture()]
    public class MarketingFlowTests : FlowTestCore {

        private class TestController : TestControllerCore {

            private MarketingInfo _marketingInfo = null;

            private TestSetKeyModel_Corp _setKey = null;

            private long _refTestRID = 0;
            private string _refRtnKey = "";

            public TestController(string p_processGrp, string p_projectName, string p_sGUIDForTestBatchNo, string p_testLogConnection)
                : base(p_processGrp, p_projectName, p_sGUIDForTestBatchNo, p_testLogConnection) {
                ;
            }

            protected override void onSetCaseList() {
                _marketingInfo = new MarketingInfo();
                _setKey = new TestSetKeyModel_Corp {
                    RefRID = 0
                };
            }

            protected override string getSetKeyJsonStr() {
                return JsonConvert.SerializeObject(_setKey);
            }

            protected override bool onRunStep(string p_key, ref TestFlowCaseModel p_t, ref object p_rtnList, ref string p_rtnMsg) {

                if (p_key == "Set:SetCorpEvent".ToLower()) {
                    if (_isContinue) {
                        SetCorpEvent(p_t, ref _refRtnKey, ref _refTestRID, ref p_rtnList, ref p_rtnMsg);
                        _setKey.RefRID = _refTestRID;
                    }
                } else {
                    return false;
                }

                return true;
            }

            public bool stepSetCorpEvent(string p_remark) {
                _KVMap["remark"] = p_remark;
                return runStep("Set", "SetCorpEvent", 0);
            }

            private void SetCorpEvent(TestFlowCaseModel pTestCase, ref string pRefKey, ref long pRefRID, ref object pRtnList, ref string pRtnMsg) {
                List<SetCorpEventResult> _rtnList = null;
                int? _rtnErrorCode = 0;
                string _rtnMsg = "";
                ActionType _actionType = ActionType.NONE;

                TestCaseModel _rtExt = JsonConvert.DeserializeObject<TestCaseModel>(pTestCase.wParamExt);
                if (_rtExt.wActionType != null) {
                    _actionType = Func.GetActionType(_rtExt.wActionType);
                    SetCorpEventRt _rt = JsonConvert.DeserializeObject<SetCorpEventRt>(pTestCase.wParams);
                    // Testing use params from senario
                    string remark = "";
                    if (_KVMap.TryGetValue("remark", out remark)) {
                        if (_rt.pLst != null && _rt.pLst.Count > 0) {
                            _rt.pLst[0].wRemark = remark;
                        }
                    }

                    _rtnList = _marketingInfo.SetCorpEvent(_rt, _actionType, ref _rtnErrorCode, ref _rtnMsg);
                }

                if (_rtnErrorCode == 0 && _rtnList != null && _rtnList.Count > 0) {
                    if (_rtnList.Count > 0) {
                        pRefRID = _rtnList.Select(s => s.RowID).FirstOrDefault();
                        pRefKey = _rtnList.Select(s => s.RowID).FirstOrDefault().ToString();
                    }
                    pRtnList = _rtnList;
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";
                } else {
                    pTestCase.wRtnErrCode = _rtnErrorCode;
                    pTestCase.wRtnMsg = _rtnMsg;
                }
                pRtnMsg = pTestCase.wRtnMsg;
            }

        }

        protected override void onSetup() {
            __projectName = "CRM";

            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            RollsMary.UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetFlowTestQueryList("CRM");
        }

        protected override ITestController createCtrl() {
            return new TestController(_processGrp, __projectName, __sGUIDForTestBatchNo, __testLogConnection);
        }

        //  [Test()]
        public void TestSetTestFlowTranDel() {
            runSetTestFlowTranDel("SetCorpEventProcess", "a713d28d-8b75-4970-95a4-a9b58cab912d");
        }

        //  [Test()]
        public void SetCorpEventProcessTest() {
            SetFlowTest("SetCorpEventProcess");
        }

        public bool stepSetCorpEvent(string p_remark) {
            return safeStep(((TestController)_ctrl).stepSetCorpEvent(p_remark));
        }

    }

}
