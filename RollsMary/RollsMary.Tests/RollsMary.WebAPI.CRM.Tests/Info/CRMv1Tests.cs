using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.CRM.Controllers.V1;
using RollsMary.WebAPI.CRM.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace RollsMary.WebAPI.CRM.Info.Tests {
    [TestFixture()]
    public class CRMv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiCRMController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_CRM");
                }

                if (__info == null)
                    __info = new ApiCRMController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void AccountOverview2015Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "AccountOverview2015")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AccountOverview2015").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRM_AgentSummaryLst _result = null;
                    List<CRM_AgentSummaryLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.AccountOverview2015(JsonConvert.DeserializeObject<CRM_AgentRt>(_t.wInputJson));
                        _rtnList = new List<CRM_AgentSummaryLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new CRM_AgentSummaryLst();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.wRtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRM_AgentSummaryLst), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void AccountPointBal2015Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "AccountPointBal2015")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AccountPointBal2015").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRM_AgentExpDrinkLst _result = null;
                    List<CRM_AgentExpDrinkLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.AccountPointBal2015(JsonConvert.DeserializeObject<CRM_GetExpDrinkRt>(_t.wInputJson));
                        _rtnList = new List<CRM_AgentExpDrinkLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new CRM_AgentExpDrinkLst();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.wRtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRM_AgentExpDrinkLst), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void AgentBalRollingMthTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "AgentBalRollingMth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AgentBalRollingMth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRM_AgentBalRollingMthLst _result = null;
                    List<CRM_AgentBalRollingMthLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.AgentBalRollingMth(JsonConvert.DeserializeObject<CRM_GetAgentBalRollingMthRt>(_t.wInputJson));
                        _rtnList = new List<CRM_AgentBalRollingMthLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new CRM_AgentBalRollingMthLst();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.wRtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRM_AgentBalRollingMthLst), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SyncExpense2015Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "SyncExpense2015")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SyncExpense2015").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRM_ExpenSync _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SyncExpense2015(JsonConvert.DeserializeObject<CRM_SetExpRt>(_t.wInputJson));

                                if (_rtnList != null) {
                                    if (_rtnList.wMsg != "") {
                                        _t.wRtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                    } else {
                                        _t.wRtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    }
                                }
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void GetVersionTest() {
            //Get version
        }


        [Test()]
        public void AccountContact2015() {
            // no need to test test
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}