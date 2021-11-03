using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.UO.Controllers.V1;
using RollsMary.WebAPI.UO.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Transactions;
using System.Linq;

namespace RollsMary.WebAPI.UO.Info.Tests {
    [TestFixture()]
    public class UOv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiUOController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_UO");
                }

                if (__info == null)
                    __info = new ApiUOController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetAgentActiveRankTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentActiveRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentActiveRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCheckInRankLst _result = null;
                    List<AgentCheckInRankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentActiveRank(_t.InputJson);
                        _rtnList = new List<AgentCheckInRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentBFExpenseSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentBFExpenseSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentBFSummaryExpLst _result = null;
                    List<AgentBFSummaryExpLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentBFExpenseSummary(_t.InputJson);
                        _rtnList = new List<AgentBFSummaryExpLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentBFPointSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentBFPointSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentBFSummaryPointLst _result = null;
                    List<AgentBFSummaryPointLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentBFPointSummary(_t.InputJson);
                        _rtnList = new List<AgentBFSummaryPointLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentCardBal")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentCardBal").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCardBalLst _result = null;
                    List<AgentCardBalLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCardBal(_t.InputJson);
                        _rtnList = new List<AgentCardBalLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentExpenseDetailTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentExpenseDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentExpenseDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentExpenseDetailLst _result = null;
                    List<AgentExpenseDetailLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentExpenseDetail(_t.InputJson);
                        _rtnList = new List<AgentExpenseDetailLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentIDCopyTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentIDCopy")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentIDCopy").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentIDCopy(_t.InputJson);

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
        public void GetAgentInHouseSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentInHouseSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentInHouseSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryPlaceLst _result = null;
                    List<AgentSummaryPlaceLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInHouseSummary(_t.InputJson);
                        _rtnList = new List<AgentSummaryPlaceLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentInHouseSummaryByCage")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentInHouseSummaryByCage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryPlaceByCageLst _result = null;
                    List<AgentSummaryPlaceByCageLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInHouseSummaryByCage(_t.InputJson);
                        _rtnList = new List<AgentSummaryPlaceByCageLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentInterestCalc")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentInterestCalc").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInterest _result = null;
                    List<AgentInterest> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInterestCalc(_t.InputJson);
                        _rtnList = new List<AgentInterest>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentLevelInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentLevelInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentLevelInfoLst _result = null;
                    List<AgentLevelInfoLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentLevelInfo(_t.InputJson);
                        _rtnList = new List<AgentLevelInfoLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentMakerDetailByTypeTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentMakerDetailByType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentMakerDetailByType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryIOUDtlLst _result = null;
                    List<AgentSummaryIOUDtlLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMakerDetailByType(_t.InputJson);
                        _rtnList = new List<AgentSummaryIOUDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentMakerSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentMakerSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentMakerSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryIOULst _result = null;
                    List<AgentSummaryIOULst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMakerSummary(_t.InputJson);
                        _rtnList = new List<AgentSummaryIOULst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentMarkerRankTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentMarkerRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentMarkerRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentIOURankLst _result = null;
                    List<AgentIOURankLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMarkerRank(_t.InputJson);
                        _rtnList = new List<AgentIOURankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentPointTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentPoint")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentPoint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPointLst _result = null;
                    List<AgentPointLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPoint(_t.InputJson, true);
                        _rtnList = new List<AgentPointLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentPointDtlByMth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentPointDtlByMth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPointDtlByMthLst _result = null;
                    List<AgentPointDtlByMthLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPointDtlByMth(_t.InputJson, true);
                        _rtnList = new List<AgentPointDtlByMthLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentRollingRankTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentRollingRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentRollingRank").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentRollingRank(_t.InputJson);
                        _rtnList = new List<AgentRollingRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentSavingDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentSavingDetail").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSavingDetail(_t.InputJson);
                        _rtnList = new List<AgentSavingDetailLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentSMSTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentSMS")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSLst _result = null;
                    List<AgentSMSLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMS(_t.InputJson);
                        _rtnList = new List<AgentSMSLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSMSLst), __testresultlist);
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
        public void GetAgentSMSByPhoneNoTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentSMSByPhoneNo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentSMSByPhoneNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSByPhoneNoLst _result = null;
                    List<AgentSMSByPhoneNoLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNo(_t.InputJson);
                        _rtnList = new List<AgentSMSByPhoneNoLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSMSByPhoneNoLst), __testresultlist);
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentSMSByPhoneNoBySequence")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentSMSByPhoneNoBySequence").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNoBySequence(_t.InputJson);
                        _rtnList = new List<AgentSMSByPhoneNoBySequenceLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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

        [Test(), Timeout(180000)]
        public void GetAgentSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryLst _result = null;
                    List<AgentSummaryLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSummary(_t.InputJson, true);
                        _rtnList = new List<AgentSummaryLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryLst), __testresultlist);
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
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentSummaryDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentSummaryDetail").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSummaryDetail(_t.InputJson);
                        _rtnList = new List<AgentSummaryDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetAgentWinlossRankTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentWinlossRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentWinlossRank").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentWinlossRank(_t.InputJson);
                        _rtnList = new List<AgentWinlossRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetCodeDictTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCodeDict")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCodeDict").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCodeDict(_t.InputJson);
                        _rtnList = new List<LookUpLangLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetCompanyCommByAgent")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCompanyCommByAgent").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCompanyCommByAgent(_t.InputJson);
                        _rtnList = new List<CompCommDrinkDtlByAgentLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetDailyForeignExchangeRateTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetDailyForeignExchangeRate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetDailyForeignExchangeRate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CurrencyRateLst _result = null;
                    List<CurrencyRateLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetDailyForeignExchangeRate(_t.InputJson);
                        _rtnList = new List<CurrencyRateLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CurrencyRateLst), __testresultlist);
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
            if (__testCaseList.Any(x => x.FunctionName == "GetFreezeDepositDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetFreezeDepositDtl").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezeDepositDtl(_t.InputJson);
                        _rtnList = new List<FreezeDepositDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetFreezeMarkerDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetFreezeMarkerDtl").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezeMarkerDtl(_t.InputJson);
                        _rtnList = new List<FreezeMarkerDtlLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetFreezePenaltyDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetFreezePenaltyDetail").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezePenaltyDetail(_t.InputJson);
                        _rtnList = new List<FreezePenaltySummaryLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetIOURecordHisTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetIOURecordHis")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetIOURecordHis").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    IOURecordHistLst _result = null;
                    List<IOURecordHistLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetIOURecordHis(_t.InputJson);
                        _rtnList = new List<IOURecordHistLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(IOURecordHistLst), __testresultlist);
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

        [Test(), Timeout(800000)]
        public void GetPenaltyDetailTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetPenaltyDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetPenaltyDetail").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetPenaltyDetail(_t.InputJson);
                        _rtnList = new List<PenaltySummaryLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetReportCommissionTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetReportCommission")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetReportCommission").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();

                    byte[] _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetReportCommission(_t.InputJson);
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
        public void GetReportExpenseTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.Part1.cs - GetRptExpTranByFilter
        }

        [Test()]
        public void GetReportMarkerTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.Part2.cs - GetMarkerReport
        }

        [Test()]
        public void GetReportMarkerForeignTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.cs - GetSpecialMarkerReport
        }

        [Test()]
        public void GetReportMarkerOperateTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.cs - GetSpecialMarkerReport
        }

        [Test()]
        public void GetReportMarkerTranTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.cs - GetCageNameList_ByCageNoList
        }

        [Test()]
        public void GetReportRollingDetailTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.Part2.cs - GetRptRollRatioEnq
        }

        [Test()]
        public void GetReportRollingSummaryTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.Part2.cs - GetRollingSum
        }

        [Test()]
        public void GetReportStoreTest() {
            //    //Done in - RollsMary.Data.Report.ReportInfo.Part1.cs - GetRptChipTranDtl
        }

        [Test()]
        public void GetVersionTest() {
            //Get version
        }


        [Test()]
        public void GetShareRollingRankTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetShareRollingRank")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetShareRollingRank").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetShareRollingRank(_t.InputJson);
                        _rtnList = new List<ShareRollingRankLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetSMSNotifySettingTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetSMSNotifySetting")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSMSNotifySetting").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SMSNotifySettingLst _result = null;
                    List<SMSNotifySettingLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSMSNotifySetting(_t.InputJson);
                        _rtnList = new List<SMSNotifySettingLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SMSNotifySettingLst), __testresultlist);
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
        public void GetSubAgentByCreateDateTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentByCreateDate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentByCreateDate").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentByCreateDate(_t.InputJson);
                        _rtnList = new List<AgentInfoLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentInfoLst();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetSubAgentCreditTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentCredit")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentCredit").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentCredit(_t.InputJson);
                        _rtnList = new List<AgentCreditLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentInfo").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentInfo(_t.InputJson);
                        _rtnList = new List<AgentInfoDtl>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentInfoDtl();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetSubAgentInfoSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentInfoSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentInfoSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SubAgentInfoSummaryLst _result = null;
                    object _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentInfoSummary(_t.InputJson);
                                               
                        if (_result != null) {
                            if (_result.wSuccess == true) {                                
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result;                               
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SubAgentInfoSummaryLst), __testresultlist);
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
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentLatest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentLatest").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentLatest(_t.InputJson);
                        _rtnList = new List<AgentInfoByTypeLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentInfoByTypeLst();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void GetSubAgentMarkerTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentMarker")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentMarker").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentMarker(_t.InputJson);
                        _rtnList = new List<AgentMarkerLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentMarkerLst();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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

        [Test(), Timeout(80000)]
        public void GetSubAgentPenaltyLstTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentPenaltyLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentPenaltyLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPenaltyLst _result = null;
                    List<AgentPenaltyLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentPenaltyLst(_t.InputJson);
                        _rtnList = new List<AgentPenaltyLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPenaltyLst), __testresultlist);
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
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentRolling")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentRolling").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentRolling(_t.InputJson);
                        _rtnList = new List<AgentRollingLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _result = new AgentRollingLst();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
            if (__testCaseList.Any(x => x.FunctionName == "GetSubAgentRollingByMonths")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetSubAgentRollingByMonths").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentRollingByMonths(_t.InputJson);
                        _rtnList = new List<AgentRollingByMonthLst>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.wMsg != null) {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong parameter.";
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
        public void SetSMSNotifySettingTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetSMSNotifySetting")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetSMSNotifySetting").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    RequestRtn _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetSMSNotifySetting(_t.InputJson);
                                if (_rtnList != null) {
                                    if (_rtnList.wSuccess == true) {
                                        _t.RtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else if (_rtnList.wMsg != null) {
                                        _t.RtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                        _rtnList = null;
                                    } else {
                                        _t.RtnMsg = "Wrong Parameter";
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