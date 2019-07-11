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

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class CRMFlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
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
                UnitTest.Data.Repository.InitRepository("CRM");
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");


                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetFlowTestQueryList("CRM");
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
            if (__testCaseList.Any(x => x.wProcessGrp == "SetCorpEventProcess")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetCorpEventProcess" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                long _refTestRID = 0;
                string _refRtnKey = "";

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    ActionType _actionType = ActionType.NONE;

                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetCorpEventResult> _rtnList = null;

                    try {

                        if (_t.wAction == "Set" && _t.wMethod == "SetCorpEvent") {
                            TestCaseModel _rt = JsonConvert.DeserializeObject<TestCaseModel>(_t.wParamExt);
                            if (_rt.wActionType != null) {
                                _actionType = Func.GetActionType(_rt.wActionType);
                                _rtnList = __marketingInfo.SetCorpEvent(JsonConvert.DeserializeObject<SetCorpEventRt>(_t.wParams), _actionType, ref _rtnErrCode, ref _rtnErrMsg);
                            }
                            
                            if (_rtnErrCode == 0 && _rtnList != null && _rtnList.Count > 0) {
                                if (_rtnList.Count > 0) {
                                    _refTestRID = _t.RowID;
                                    _refRtnKey = _rtnList.Select(s => s.RowID).FirstOrDefault().ToString();
                                    _rtnErrCode = 0;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                }
                            } else {
                                _rtnErrCode = (int)_rtnErrCode;
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetKeyFlowTran") {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            if (_refRtnKey != "" &&  _refTestRID > 0) {
                             //   _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _refTestRID, _t, _refRtnKey, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                if (_status) {
                                    _rtnList = new List<SetCorpEventResult>();
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                } else {
                                    _rtnList = null;
                                    _t.wRtnErrCode = _rtnErrorCode;
                                    _t.wRtnMsg = _rtnErrMsg;
                                    _rtnMsg = _rtnErrMsg;
                                }
                            } else {
                                _status = false;
                                _rtnList = null;
                                _t.wRtnErrCode = 1000;
                                _t.wRtnMsg = "No Ref. Key Return";
                                _rtnMsg = "No Ref. Key Return";
                            }

                          
                        } 
                        /*else if (_t.wAction == "Set" && _t.wMethod == "SetKeyAndCompareTran") {
                            string _rtn = "";
                            bool _status = false;
                            long _rid = 0;
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, _rt.pRefKey, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            _refTestRID = _t.RowID;
                            if (_status) {
                                //_refTestRID = _rt.pRowID;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _refTestRID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = new ResponseBaseModel();
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = null;
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        }
                        */
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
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
                string msg = "No insert record into RollsMary.TestFlow_Rm table for testing.";
                __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
