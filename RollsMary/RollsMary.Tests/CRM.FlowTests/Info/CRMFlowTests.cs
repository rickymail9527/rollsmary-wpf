using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Diagnostics;
using CRM.Data.DataContext.MarketingDataContext;
using CRM.Data.RequestModels.Marketing;
using RollsMary.Share.Global.Constants;
using Crm.Data.FlowTests.Models;

namespace CRM.Data.FlowTests {
    [TestFixture()]
    public class CRMFlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        private CRM.Data.Infos.Marketing.MarketingInfo __marketingInfo = null;
        private string __testLogConnection = "";

        private List<TestFlowResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        string __projectName = "CRM";

        [OneTimeSetUp]
        public void Setup() {
            try {
                __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;
                RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
                RollsMary.UnitTest.Data.Repository.InitRepository("ROLLSMARY");


                if (__testCaseList == null) {
                    __testCaseList = RollsMary.UnitTest.Data.Repository.GetFlowTestQueryList("CRM");
                }

                if (__marketingInfo == null)
                    __marketingInfo = new CRM.Data.Infos.Marketing.MarketingInfo();



                if (__testresultlist == null)
                    __testresultlist = new List<TestFlowResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "CRM");

            } catch (System.Exception ex) {

                throw;
            }
        }

        [Test()]
        public void SetCorpEventProcessTest() {
            SetFlowTest("SetCorpEventProcess");
        }

        public void SetFlowTest(string pProcessGrp) {
            if (__testCaseList.Any(x => x.wProcessGrp == pProcessGrp)) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == pProcessGrp && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                long _refTestRID = 0;
                string _refRtnKey = "";
                bool _isContinue = true;

                TestSetKeyModel_Corp _setKey = new TestSetKeyModel_Corp {
                    RefRID = 0
                };

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetCorpEvent" && _isContinue) {
                            SetCorpEvent(_t, ref _refRtnKey, ref _refTestRID, ref _rtnList, ref _rtnMsg);
                            _setKey.RefRID = _refTestRID;
                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            Func.DataCompare(__sGUIDForTestBatchNo, _t, JsonConvert.SerializeObject(_setKey), _isContinue, __testLogConnection, __projectName, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnMsg);
                        }

                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        _isContinue = false;
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into RollsMary_TestFlow table for testing.";
                __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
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
                _rtnList = __marketingInfo.SetCorpEvent(_rt, _actionType, ref _rtnErrorCode, ref _rtnMsg);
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

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
