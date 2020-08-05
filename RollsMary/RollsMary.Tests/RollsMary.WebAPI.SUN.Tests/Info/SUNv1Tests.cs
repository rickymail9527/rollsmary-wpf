using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.RequestModels.Report;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels;
using RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels;
using RollsMary.WebAPI.SUN.Models.RequestModels;
using RollsMary.WebAPI.SUN.Models.ResponseModels.SUNPOS;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;
using WebAPITestModel = RollsMary.Data.RequestModels.WebApi.WebAPITestModel;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class SUNv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSUNController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN");
                }

                if (__info == null)
                    __info = new ApiSUNController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetAgentTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgent")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgent").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInfoLst _result = null;
                    List<AgentInfoLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgent(_t.wInputJson);
                        _rtnList = new List<AgentInfoLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoLst), __testresultlist);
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
        public void GetAgentActiveRankTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentActiveRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentActiveRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    AgentCheckInRankLst _result = null;
                    List<AgentCheckInRankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentActiveRank(_t.wInputJson);
                        _rtnList = new List<AgentCheckInRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCheckInRankLst), __testresultlist);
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
        public void GetAgentBFExpenseSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentBFExpenseSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBFExpenseSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentBFSummaryExpLst _result = null;
                    List<AgentBFSummaryExpLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentBFExpenseSummary(_t.wInputJson);
                        _rtnList = new List<AgentBFSummaryExpLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentBFSummaryExpLst), __testresultlist);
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
        public void GetAgentBFPointSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentBFPointSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBFPointSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentBFSummaryPointLst _result = null;
                    List<AgentBFSummaryPointLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentBFPointSummary(_t.wInputJson);
                        _rtnList = new List<AgentBFSummaryPointLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentBFSummaryPointLst), __testresultlist);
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
        public void GetAgentCardBalTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCardBal")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCardBal").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCardBalLst _result = null;
                    List<AgentCardBalLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCardBal(_t.wInputJson);
                        _rtnList = new List<AgentCardBalLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCardBalLst), __testresultlist);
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
        public void GetAgentCommissionTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCommission")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCommission").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCommissionLst _result = null;
                    List<AgentCommissionLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCommission(_t.wInputJson);
                        _rtnList = new List<AgentCommissionLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCommissionLst), __testresultlist);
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
        public void GetAgentContactDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentContactDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentContactDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentContactDtlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentContactDtl(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentContactDtlResult), __testresultlist);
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
        public void GetAgentCredit_AgentCodeIn_V2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCredit_AgentCodeIn_V2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_AgentCodeIn_V2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentCredit_AgentCodeIn_V2Result> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentCredit_AgentCodeIn_V2(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentCredit_AgentCodeIn_V2Result), __testresultlist);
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
        public void GetAgentDataRptTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentDataRpt")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentDataRpt").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentSummary_ForAgentDataRptResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentDataRpt(rt.pAgentCodeIn);

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentSummary_ForAgentDataRptResult), __testresultlist);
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
        public void GetAgentExpenseDetailTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentExpenseDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentExpenseDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentExpenseDetailLst _result = null;
                    List<AgentExpenseDetailLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentExpenseDetail(_t.wInputJson);
                        _rtnList = new List<AgentExpenseDetailLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentExpenseDetailLst), __testresultlist);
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
        public void GetAgentInHouseSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInHouseSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryPlaceLst _result = null;
                    List<AgentSummaryPlaceLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInHouseSummary(_t.wInputJson);
                        _rtnList = new List<AgentSummaryPlaceLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentSummaryPlaceLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryPlaceLst), __testresultlist);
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
        public void GetAgentInHouseSummaryByCageTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInHouseSummaryByCage")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummaryByCage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryPlaceByCageLst _result = null;
                    List<AgentSummaryPlaceByCageLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInHouseSummaryByCage(_t.wInputJson);
                        _rtnList = new List<AgentSummaryPlaceByCageLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryPlaceByCageLst), __testresultlist);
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
        public void GetAgentInterestCalcTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInterestCalc")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInterestCalc").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInterest _result = null;
                    List<AgentInterest> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInterestCalc(_t.wInputJson);
                        _rtnList = new List<AgentInterest>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInterest), __testresultlist);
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
        public void GetAgentLevelInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLevelInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLevelInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentLevelInfoLst _result = null;
                    List<AgentLevelInfoLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentLevelInfo(_t.wInputJson);
                        _rtnList = new List<AgentLevelInfoLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentLevelInfoLst), __testresultlist);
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
        public void GetAgentMarkerDetailByTypeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMarkerDetailByType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarkerDetailByType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryIOUDtlLst _result = null;
                    List<AgentSummaryIOUDtlLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMarkerDetailByType(_t.wInputJson);
                        _rtnList = new List<AgentSummaryIOUDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryIOUDtlLst), __testresultlist);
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
        public void GetAgentMarkerInHKDTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMarkerInHKD")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarkerInHKD").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentMarkerInHKDLst _result = null;
                    List<AgentMarkerInHKDLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMarkerInHKD(_t.wInputJson);
                        _rtnList = new List<AgentMarkerInHKDLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentMarkerInHKDLst), __testresultlist);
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
        public void GetAgentMarkerRankTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMarkerRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarkerRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentIOURankLst _result = null;
                    List<AgentIOURankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMarkerRank(_t.wInputJson);
                        _rtnList = new List<AgentIOURankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentIOURankLst), __testresultlist);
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
        public void GetAgentMarkerSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMarkerSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarkerSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryIOULst _result = null;
                    List<AgentSummaryIOULst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMarkerSummary(_t.wInputJson);
                        _rtnList = new List<AgentSummaryIOULst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryIOULst), __testresultlist);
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
        public void GetAgentMDDataTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMDData")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMDData").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentDataLst _result = null;
                    List<AgentDataLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMDData(_t.wInputJson);
                        _rtnList = new List<AgentDataLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentDataLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentDataLst), __testresultlist);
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
        public void GetAgentMDWinLossTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMDWinLoss")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMDWinLoss").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentWinLossLst _result = null;
                    List<AgentWinLossLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMDWinLoss(_t.wInputJson);
                        _rtnList = new List<AgentWinLossLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentWinLossLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentWinLossLst), __testresultlist);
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
        public void GetAgentMDWinLossV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMDWinLossV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMDWinLossV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentWinLossLstV2 _result = null;
                    List<AgentWinLossLstV2> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMDWinLossV2(_t.wInputJson);
                        _rtnList = new List<AgentWinLossLstV2>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentWinLossLstV2();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentWinLossLstV2), __testresultlist);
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
        public void GetAgentNetPointInHKDTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentNetPointInHKD")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentNetPointInHKD").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentNetPointInHKDLst _result = null;
                    List<AgentNetPointInHKDLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentNetPointInHKD(_t.wInputJson);
                        _rtnList = new List<AgentNetPointInHKDLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentNetPointInHKDLst), __testresultlist);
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
        public void GetAgentPointTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPoint")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPoint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPointLst _result = null;
                    List<AgentPointLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPoint(_t.wInputJson);
                        _rtnList = new List<AgentPointLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPointLst), __testresultlist);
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
        public void GetAgentPointDtlByMthTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPointDtlByMth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPointDtlByMth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPointDtlByMthLst _result = null;
                    List<AgentPointDtlByMthLst> _rtnList = null;
                    bool pIsUnitTestMode = true;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPointDtlByMth(_t.wInputJson, pIsUnitTestMode);
                        _rtnList = new List<AgentPointDtlByMthLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPointDtlByMthLst), __testresultlist);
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
        public void GetAgentQRCodeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentQRCode")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentQRCode").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentQRCode(_t.wInputJson);

                        if (_rtnList != null) {
                            if (_rtnList.Length != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetAgentQRCodeTestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentQRCodeTest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentQRCodeTest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    string _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentQRCodeTest(_t.wInputJson);

                        if (_rtnList != null) {
                            if (_rtnList.Length != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetAgentRelationTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentRelation")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelation").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentRelationResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentRelation(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentRelationResult), __testresultlist);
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
        public void GetAgentRollingRankTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentRollingRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRollingRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentRollingRankLst _result = null;
                    List<AgentRollingRankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentRollingRank(_t.wInputJson);
                        _rtnList = new List<AgentRollingRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentRollingRankLst), __testresultlist);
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
        public void GetAgentSavingDetailTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSavingDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSavingDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSavingDetailLst _result = null;
                    List<AgentSavingDetailLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSavingDetail(_t.wInputJson);
                        _rtnList = new List<AgentSavingDetailLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSavingDetailLst), __testresultlist);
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
        public void GetAgentSMSByPhoneNoBySequenceTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMSByPhoneNoBySequence")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNoBySequence").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSByPhoneNoBySequenceLst _result = null;
                    List<AgentSMSByPhoneNoBySequenceLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNoBySequence(_t.wInputJson);
                        _rtnList = new List<AgentSMSByPhoneNoBySequenceLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSMSByPhoneNoBySequenceLst), __testresultlist);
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
        public void GetAgentSpecDiffCommDetailByTypeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSpecDiffCommDetailByType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSpecDiffCommDetailByType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSpecDiffCommDetailByTypeLst _result = null;
                    List<AgentSpecDiffCommDetailByTypeLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSpecDiffCommDetailByType(_t.wInputJson);
                        _rtnList = new List<AgentSpecDiffCommDetailByTypeLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSpecDiffCommDetailByTypeLst), __testresultlist);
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
        public void GetAgentSpecDiffCommissionTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSpecDiffCommission")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSpecDiffCommission").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSpecDiffCommissionLst _result = null;
                    List<AgentSpecDiffCommissionLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSpecDiffCommission(_t.wInputJson);
                        _rtnList = new List<AgentSpecDiffCommissionLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSpecDiffCommissionLst), __testresultlist);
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
        public void GetAgentSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<AgentSummaryLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentSummary(_t.wInputJson);

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMsg != null) {
                                _t.wRtnMsg = _rtnList.Content.wMsg;
                                _rtnMsg = _rtnList.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content.data.ToList(); } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryLst), __testresultlist);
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
        public void GetAgentSummaryDetailTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSummaryDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryDtlLst _result = null;
                    List<AgentSummaryDtlLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSummaryDetail(_t.wInputJson);
                        _rtnList = new List<AgentSummaryDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryDtlLst), __testresultlist);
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
        public void GetAgentSummaryInHKDTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSummaryInHKD")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryInHKD").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryInHKDLst _result = null;
                    List<AgentSummaryInHKDLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSummaryInHKD(_t.wInputJson);
                        _rtnList = new List<AgentSummaryInHKDLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryInHKDLst), __testresultlist);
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
        public void GetAgentWinlossRankTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentWinlossRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentWinlossRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentWinlossRankLst _result = null;
                    List<AgentWinlossRankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentWinlossRank(_t.wInputJson);
                        _rtnList = new List<AgentWinlossRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentWinlossRankLst), __testresultlist);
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
        public void GetChipiDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetChipiDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipiDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CHIPIDtlLst _result = null;
                    List<CHIPIDtlLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetChipiDtl(_t.wInputJson);
                        _rtnList = new List<CHIPIDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CHIPIDtlLst), __testresultlist);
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
        public void GetCodeDictTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCodeDict")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCodeDict").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LookUpLangLst _result = null;
                    List<LookUpLangLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCodeDict(_t.wInputJson);
                        _rtnList = new List<LookUpLangLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LookUpLangLst), __testresultlist);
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
        public void GetCompanyCommByAgentTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCompanyCommByAgent")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompanyCommByAgent").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CompCommDrinkDtlByAgentLst _result = null;
                    List<CompCommDrinkDtlByAgentLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCompanyCommByAgent(_t.wInputJson);
                        _rtnList = new List<CompCommDrinkDtlByAgentLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CompCommDrinkDtlByAgentLst), __testresultlist);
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
        public void GetCreditTran_ForAgentDataRptTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditTran_ForAgentDataRpt")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditTran_ForAgentDataRpt").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCreditTran_ForAgentDataRptResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCreditTran_ForAgentDataRpt(rt.pAgentCodeIn);

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditTran_ForAgentDataRptResult), __testresultlist);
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
        public void GetFreezeDepositDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetFreezeDepositDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezeDepositDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    FreezeDepositDtlLst _result = null;
                    List<FreezeDepositDtlLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezeDepositDtl(_t.wInputJson);
                        _rtnList = new List<FreezeDepositDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(FreezeDepositDtlLst), __testresultlist);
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
        public void GetFreezeMarkerDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetFreezeMarkerDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezeMarkerDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    FreezeMarkerDtlLst _result = null;
                    List<FreezeMarkerDtlLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezeMarkerDtl(_t.wInputJson);
                        _rtnList = new List<FreezeMarkerDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(FreezeMarkerDtlLst), __testresultlist);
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
        public void GetFreezePenaltyDetailTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetFreezePenaltyDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezePenaltyDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    FreezePenaltySummaryLst _result = null;
                    List<FreezePenaltySummaryLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezePenaltyDetail(_t.wInputJson);
                        _rtnList = new List<FreezePenaltySummaryLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(FreezePenaltySummaryLst), __testresultlist);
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
        public void GetGetAgentYearMonthTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetGetAgentYearMonth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetGetAgentYearMonth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentYearMonthResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetGetAgentYearMonth(rt.pAgentCodeIn);

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentYearMonthResult), __testresultlist);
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
        public void GetPenaltyDetailTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPenaltyDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPenaltyDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    PenaltySummaryLst _result = null;
                    List<PenaltySummaryLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetPenaltyDetail(_t.wInputJson);
                        _rtnList = new List<PenaltySummaryLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(PenaltySummaryLst), __testresultlist);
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
        public void GetPhotoTest() {
            //private method
        }

        [Test()]
        public void GetReportCommissionTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportCommission")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportCommission").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportCommission(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportMarkerTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportMarker")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarker").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportMarker(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportMarkerForeignTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportMarkerForeign")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarkerForeign").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportMarkerForeign(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportMarkerOperateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportMarkerOperate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarkerOperate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportMarkerOperate(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportMarkerTranTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportMarkerTran")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarkerTran").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportMarkerTran(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportRollingDetailTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportRollingDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportRollingDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportRollingDetail(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportRollingSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportRollingSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportRollingSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportRollingSummary(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetReportStoreTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportStore")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportStore").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportStore(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void GetRptAgentDataTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRptAgentData")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentData").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptAgentDataResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetRptAgentData(rt.pAgentCodeIn);

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptAgentDataResult), __testresultlist);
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
        public void GetRptMDLastCheckInTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRptMDLastCheckIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDLastCheckIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptMDLastCheckInResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetRptMDLastCheckIn(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptMDLastCheckInResult), __testresultlist);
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
        public void GetRptMDLastCheckInRemarkTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRptMDLastCheckInRemark")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDLastCheckInRemark").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptMDLastCheckInRemarkResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetRptMDLastCheckInRemark(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptMDLastCheckInRemarkResult), __testresultlist);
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
        public void GetRptMDWinLossInfoV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRptMDWinLossInfoV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossInfoV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptMDWinLossInfoV2Result> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetRptMDWinLossInfoV2(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptMDWinLossInfoV2Result), __testresultlist);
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
        public void GetRptMDWinLossInfoV3Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRptMDWinLossInfoV3")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossInfoV3").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentWinLossLstV3 _result = null;
                    List<AgentWinLossLstV3> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetRptMDWinLossInfoV3(_t.wInputJson);
                        _rtnList = new List<AgentWinLossLstV3>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentWinLossLstV3();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentWinLossLstV3), __testresultlist);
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
        public void GetRptMDWinLossRateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRptMDWinLossRate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossRate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptMDWinLossRateResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetRptMDWinLossRate(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptMDWinLossRateResult), __testresultlist);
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
        public void GetShareRollingRankTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetShareRollingRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShareRollingRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    ShareRollingRankLst _result = null;
                    List<ShareRollingRankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetShareRollingRank(_t.wInputJson);
                        _rtnList = new List<ShareRollingRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(ShareRollingRankLst), __testresultlist);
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
        public void GetSubAgentCreditTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentCredit")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentCredit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCreditLst _result = null;
                    List<AgentCreditLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentCredit(_t.wInputJson);
                        _rtnList = new List<AgentCreditLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCreditLst), __testresultlist);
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
        public void GetSubAgentInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInfoDtl _result = null;
                    List<AgentInfoDtl> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentInfo(_t.wInputJson);
                        _rtnList = new List<AgentInfoDtl>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentInfoDtl();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoDtl), __testresultlist);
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
        public void GetSubAgentLatestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentLatest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentLatest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInfoByTypeLst _result = null;
                    List<AgentInfoByTypeLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentLatest(_t.wInputJson);
                        _rtnList = new List<AgentInfoByTypeLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentInfoByTypeLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoByTypeLst), __testresultlist);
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
        public void GetSubAgentLevelInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentLevelInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentLevelInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SubAgentLevelInfoLst _result = null;
                    List<SubAgentLevelInfoLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentLevelInfo(_t.wInputJson);
                        _rtnList = new List<SubAgentLevelInfoLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new SubAgentLevelInfoLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SubAgentLevelInfoLst), __testresultlist);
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
        public void GetSubAgentMarkerTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentMarker")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentMarker").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentMarkerLst _result = null;
                    List<AgentMarkerLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentMarker(_t.wInputJson);
                        _rtnList = new List<AgentMarkerLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentMarkerLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentMarkerLst), __testresultlist);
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
        public void GetSubAgentRollingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentRolling")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentRolling").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentRollingLst _result = null;
                    List<AgentRollingLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentRolling(_t.wInputJson);
                        _rtnList = new List<AgentRollingLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentRollingLst();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentRollingLst), __testresultlist);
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
        public void GetSubAgentRollingByMonthsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentRollingByMonths")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentRollingByMonths").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentRollingByMonthLst _result = null;
                    List<AgentRollingByMonthLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentRollingByMonths(_t.wInputJson);
                        _rtnList = new List<AgentRollingByMonthLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentRollingByMonthLst), __testresultlist);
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
        public void SUN_GetAgentMDWinLossMthDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUN_GetAgentMDWinLossMthDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUN_GetAgentMDWinLossMthDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUN_GetAgentMDWinLossMthDtlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUN_GetAgentMDWinLossMthDtl(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUN_GetAgentMDWinLossMthDtlResult), __testresultlist);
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
        public void SUNCRM_GetAgentLastEntryGiftTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentLastEntryGift")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentLastEntryGift").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentLastEntryGiftResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentLastEntryGift(JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Count != 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentLastEntryGiftResult), __testresultlist);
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
        public void GetVersionTest() {
            //Get version
        }

        [Test()]
        public void GetReportExpenseTest() {
            //return byte
        }

        [Test()]
        public void GetAgentInfoByQRTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInfoByQR")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInfoByQR").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetAgentInfoByQRRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentInfoByQR(JsonConvert.DeserializeObject<GetAgentInfoByQRRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            string _msg = _rtnList.Content.wMessage;

                            if (_msg == "Success") {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_msg != "") {
                                _t.wRtnMsg = _msg;
                                _rtnMsg = _msg;
                            } else {
                                _t.wRtnMsg = "Unknown";
                                _rtnMsg = "Unknown";
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentInfoByQRRp), __testresultlist);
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
        public void GetCreditControlNotice_ByNoticeGrpTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlNotice_ByNoticeGrp")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNotice_ByNoticeGrp").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlNotice_ByNoticeGrpRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCreditControlNotice_ByNoticeGrp(JsonConvert.DeserializeObject<GetCreditControlNotice_ByNoticeGrpRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlNotice_ByNoticeGrpRp), __testresultlist);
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
        public void GetCreditControlNotice_ByRowIDTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlNotice_ByRowID")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNotice_ByRowID").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlNotice_ByRowIDRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCreditControlNotice_ByRowID(JsonConvert.DeserializeObject<GetCreditControlNotice_ByRowIDRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlNotice_ByRowIDRp), __testresultlist);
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
        public void GetCreditNoticeGroupListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditNoticeGroupList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditNoticeGroupList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditNoticeGroupListRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCreditNoticeGroupList();

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditNoticeGroupListRp), __testresultlist);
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
        public void GetGroupContact_ByAgentCodeInTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetGroupContact_ByAgentCodeIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetGroupContact_ByAgentCodeIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetGroupContact_ByAgentCodeInRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetGroupContact_ByAgentCodeIn(JsonConvert.DeserializeObject<GetGroupContact_ByAgentCodeInRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetGroupContact_ByAgentCodeInRp), __testresultlist);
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
        public void GetTotalCreditApplicationsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTotalCreditApplications")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTotalCreditApplications").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetTotalCreditApplicationsRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetTotalCreditApplications(JsonConvert.DeserializeObject<GetTotalCreditApplicationsRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTotalCreditApplicationsRp), __testresultlist);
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
        public void GetCreditControlContactPastSolutionTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlContactPastSolution")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContactPastSolution").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlContactPastSolutionRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))   
                            _rtnList = __info.GetCreditControlContactPastSolution(JsonConvert.DeserializeObject<GetCreditControlContactPastSolutionRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlContactPastSolutionRp), __testresultlist);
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
        public void GetCreditControlDashboardTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlDashboard")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlDashboard").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlDashboardRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditControlDashboard();

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlDashboardRp), __testresultlist);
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
        public void GetCreditControlFollowReportByAgentCodeInTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlFollowReportByAgentCodeIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlFollowReportByAgentCodeIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlFollowReportByAgentCodeInRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditControlFollowReportByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlFollowReportByAgentCodeInRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlFollowReportByAgentCodeInRp), __testresultlist);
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
        public void GetCreditControlNotice_ByNoticeGrpV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlNotice_ByNoticeGrpV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNotice_ByNoticeGrpV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlNotice_ByNoticeGrpV2Rp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditControlNotice_ByNoticeGrpV2(JsonConvert.DeserializeObject<GetCreditControlNotice_ByNoticeGrpV2Rt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlNotice_ByNoticeGrpV2Rp), __testresultlist);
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
        public void GetCreditControlNoticeAndApproverLst_ByRowIDTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlNoticeAndApproverLst_ByRowID")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNoticeAndApproverLst_ByRowID").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlNoticeAndApproverLst_ByRowIDRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditControlNoticeAndApproverLst_ByRowID(JsonConvert.DeserializeObject<GetCreditControlNoticeAndApproverLst_ByRowIDRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlNoticeAndApproverLst_ByRowIDRp), __testresultlist);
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
        public void GetCreditFollowSnapshotTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditFollowSnapshot")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditFollowSnapshot").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditFollowSnapshotRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditFollowSnapshot(JsonConvert.DeserializeObject<GetCreditFollowSnapshotRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditFollowSnapshotRp), __testresultlist);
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
        public void GetCreditFollowSnapshotAgentListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditFollowSnapshotAgentList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditFollowSnapshotAgentList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditFollowSnapshotAgentListRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditFollowSnapshotAgentList(JsonConvert.DeserializeObject<GetCreditFollowSnapshotAgentListRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditFollowSnapshotAgentListRp), __testresultlist);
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
        public void GetCreditControlNoticeDocument_ByRowIDTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlNoticeDocument_ByRowID")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNoticeDocument_ByRowID").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetCreditControlNoticeDocument_ByRowIDRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCreditControlNoticeDocument_ByRowID(JsonConvert.DeserializeObject<GetCreditControlNoticeDocument_ByRowIDRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditControlNoticeDocument_ByRowIDRp), __testresultlist);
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
        public void GetAgentStoreTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentStore")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentStore").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUN_GetAgent_ExistRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAgentStore(_t.wInputJson);

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUN_GetAgent_ExistRp), __testresultlist);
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
        public void SUN_GetRollingRatingByPeriodTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUN_GetRollingRatingByPeriod")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUN_GetRollingRatingByPeriod").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetRollingRatingByPeriodRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.SUN_GetRollingRatingByPeriod(JsonConvert.DeserializeObject<GetRollingRatingByPeriodRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wSuccess) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRollingRatingByPeriodRp), __testresultlist);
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
        public void SUNPOS_GetAgentQRCodeStrTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNPOS_GetAgentQRCodeStr")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNPOS_GetAgentQRCodeStr").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUNPOS_GetAgentQRCodeStrRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.SUNPOS_GetAgentQRCodeStr(JsonConvert.DeserializeObject<SUNPOS_GetAgentQRCodeStrRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wQRString != "") {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNPOS_GetAgentQRCodeStrRp), __testresultlist);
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
        public void SUNPOS_GetAgentQRCodeImageTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNPOS_GetAgentQRCodeImage")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNPOS_GetAgentQRCodeImage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUNPOS_GetAgentQRCodeImageRp _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.SUNPOS_GetAgentQRCodeImage(JsonConvert.DeserializeObject<SUNPOS_GetAgentQRCodeImageRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.wQRCode != null) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnMsg = "Return null";
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNPOS_GetAgentQRCodeImageRp), __testresultlist);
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
        public void CheckActiveYearMthTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "CheckActiveYearMth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckActiveYearMth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    bool _flag = false;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<string> _rtnList = null;
                    string _yearMth = "";                    
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                            _flag = __info.CheckActiveYearMth(rt.pYearMth, ref _yearMth, ref _rtnMsg);
                        }

                        if (_rtnList != null) {
                            if (_flag == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add("Success");
                            } else {
                                _t.wRtnMsg = _rtnMsg;
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void CheckDateTimeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "CheckDateTime")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckDateTime").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    bool _flag = false;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<string> _rtnList = null;
                    DateTime _outDateTime = System.DateTime.Now;
                    DateTime _outToDateTime = System.DateTime.Now;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                            _flag = __info.CheckDateTime(rt.pDateTime, rt.pToDateTime, ref _outToDateTime, ref _outToDateTime, ref _rtnMsg);
                        }

                        if (_rtnList != null) {
                            if (_flag == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add("Success");
                            } else {
                                _t.wRtnMsg = _rtnMsg;
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void CheckDateTime2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "CheckDateTime2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckDateTime2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    bool _flag = false;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<string> _rtnList = null;                    
                    DateTime _outToDateTime = System.DateTime.Now;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                            _flag = __info.CheckDateTime(rt.pDateTime,  ref _outToDateTime, ref _rtnMsg);
                        }

                        if (_rtnList != null) {
                            if (_flag == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add("Success");
                            } else {
                                _t.wRtnMsg = _rtnMsg;
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void CheckReportDateTimeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "CheckReportDateTime")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckReportDateTime").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    bool _flag=false;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<string> _rtnList = null;
                    DateTime _OutDateTime = System.DateTime.Now;
                    DateTime _OutToDateTime = System.DateTime.Now;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);                          
                            _flag = __info.CheckReportDateTime(rt.pDateTime, rt.pToDateTime, ref _OutToDateTime, ref _OutToDateTime, ref _rtnMsg);
                        }

                        if (_rtnList != null) {
                            if (_flag == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add("Success");
                            } else {
                                _t.wRtnMsg = _rtnMsg;
                                _rtnMsg = "Return null";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        public void SetBindingSunAppTelTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetBindingSunAppTel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetBindingSunAppTel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    RequestRtn _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetBindingSunAppTel(_t.wInputJson);
                                if (_rtnList != null) {
                                    if (_rtnList.wSuccess == true) {
                                        _t.wRtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else if (_rtnList.wMsg != null) {
                                        _t.wRtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                        _rtnList = null;
                                    } else {
                                        _t.wRtnMsg = "Wrong Parameter";
                                        _rtnMsg = "Wrong Parameter";
                                        _rtnList = null;
                                    }
                                }
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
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
        public void SetSunAppTelSyncTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetSunAppTelSync")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetSunAppTelSync").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    RequestRtn _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetSunAppTelSync(JsonConvert.DeserializeObject<SUN_SetSunAppTelSyncRt>(_t.wInputJson));
                                if (_rtnList != null) {
                                    if (_rtnList.wSuccess == true) {
                                        _t.wRtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else if (_rtnList.wMsg != null) {
                                        _t.wRtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                        _rtnList = null;
                                    } else {
                                        _t.wRtnMsg = "Wrong Parameter";
                                        _rtnMsg = "Wrong Parameter";
                                        _rtnList = null;
                                    }
                                }
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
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

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}