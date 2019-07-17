using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.DataContext;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Diagnostics;

using RollsMary.Data.DataContext;
using RollsMaryPokerWebApiInfo = RollsMary.WebAPI.POKER.Info.DataAccessObject;
using RollsMary.WebAPI.POKER.Models.RequestModels;
using RollsMary.WebAPI.POKER.Models.ResponseModels;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class PokerFlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
        private RollsMaryPokerWebApiInfo __pokerInfo = null;
        private string __testLogConnection = "";

        private List<TestFlowResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetFlowTestQueryList("ROLLSMARY");
                }

                if (__pokerInfo == null)
                    __pokerInfo = new RollsMaryPokerWebApiInfo();



                if (__testresultlist == null)
                    __testresultlist = new List<TestFlowResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception ex) {

                throw;
            }
        }

        [Test()]
        public void SetAndGetProcessPokerTranTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetAndGetProcessPokerTran")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetAndGetProcessPokerTran" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                long _refTestRID = 0;
                

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                                      
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    ResponseBaseModel _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetProcessPokerTran") {
                            _rtnList = __pokerInfo.SetProcessPokerTran(JsonConvert.DeserializeObject<SetProcessPokerTranPokerRt>(_t.wParams));

                            if (_rtnList != null) {
                                if (_rtnList.code == "0") {
                                    refKey = "99000000010263";  //_rtnList.RowID.ToString();
                                    _rtnErrCode = 0;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                } else {
                                    _rtnErrCode = int.Parse(_rtnList.code);
                                    _t.wRtnErrCode = int.Parse(_rtnList.code);
                                    _t.wRtnMsg = _rtnList.msg;
                                    _rtnMsg = _rtnList.msg;
                                }
                            } else {
                                _rtnErrCode = 1000;
                                _t.wRtnErrCode = 1000;
                                _t.wRtnMsg = "Unexpected Error";
                                _rtnMsg = "Unexpected Error";
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetKeyAndCompareTran" && refKey != "") {
                            string _rtn = "";
                            bool _status = false;
                            long _rid = 0;
                           // TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                          //  _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, refKey, 0,  __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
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
                            //_status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _refTestRID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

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
