using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Helper;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.LIMO.Controllers.V1;
using RollsMary.WebAPI.LIMO.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace RollsMary.WebAPI.LIMO.Info.Tests {
    [TestFixture()]
    public class LIMOv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiLIMOController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_LIMO");
                }

                if (__info == null)
                    __info = new ApiLIMOController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetVersionTest() {
            //Get version
        }


        [Test()]
        public void AgentSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "AgentSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "AgentSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_AgentInfo _result = null;
                    string _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.AgentSummary(JsonConvert.DeserializeObject<LIMO_GetAgentRt>(_t.InputJson));

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.agent_rid;
                                _result = new LIMO_AgentInfo();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_AgentInfo), __testresultlist);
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
        public void GetCustomerDailyRollingTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCustomerDailyRolling")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerDailyRolling").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_CustomerDailyRollingList _result = null;
                    List<LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            LIMO_GetCustomerDailyRollingRt _rt = JsonConvert.DeserializeObject<LIMO_GetCustomerDailyRollingRt>(_t.InputJson);                         
                            _rt.StartDatetime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day);
                            _result = __info.GetCustomerDailyRolling(_rt);
                        }

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_CustomerDailyRollingList), __testresultlist);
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
        public void GetCustomerIdentityTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCustomerIdentity")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerIdentity").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_GetCustomerIdentityList _result = null;
                    List<LIMO_GetCustomerIdentityList.LIMO_GetCustomerIdentity> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCustomerIdentity(JsonConvert.DeserializeObject<LIMO_GetCustomerIdentityRt>(_t.InputJson));

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_GetCustomerIdentityList), __testresultlist);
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
        public void GetCustomerProfileTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCustomerProfile")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerProfile").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_CustomerProfileList _result = null;
                    List<LIMO_CustomerProfileList.LIMO_CustomerProfile> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {             
                            _result = __info.GetCustomerProfile(JsonConvert.DeserializeObject<LIMO_GetCustomerProfileRt>(_t.InputJson));

                        }

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_CustomerProfileList), __testresultlist);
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
        public void GetCustomerProfileByAgentCodeInTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCustomerProfileByAgentCodeIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerProfileByAgentCodeIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_CustomerProfileByAgentCodeInList _result = null;
                    List<LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCustomerProfileByAgentCodeIn(JsonConvert.DeserializeObject<LIMO_GetCustomerProfileByAgentCodeInRt>(_t.InputJson));

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_CustomerProfileByAgentCodeInList), __testresultlist);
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
        public void GetLimoOrderMaxUpdDtTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetLimoOrderMaxUpdDt")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetLimoOrderMaxUpdDt").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_GetLimoOrderMaxUpdDt _result = null;
                    string _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetLimoOrderMaxUpdDt();

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.maxUpdDt;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_GetLimoOrderMaxUpdDt), __testresultlist);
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
        public void GetPointCommInfoTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetPointCommInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetPointCommInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_GetPointCommInfoList _result = null;
                    List<LIMO_GetPointCommInfoList.LIMO_PointCommInfo> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetPointCommInfo(JsonConvert.DeserializeObject<LIMO_GetPointCommInfoRt>(_t.InputJson));

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_GetPointCommInfoList), __testresultlist);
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
        public void GetServiceCounterTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetServiceCounter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetServiceCounter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_GetServiceCounterList _result = null;
                    List<LIMO_GetServiceCounterList.LIMO_GetServiceCounter> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetServiceCounter(JsonConvert.DeserializeObject<LIMO_GetServiceCounterRt>(_t.InputJson));

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_GetServiceCounterList), __testresultlist);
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
        public void GetProgramCentreAgentTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetProgramCentreAgent")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetProgramCentreAgent").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_GetProgramCentreAgentList _result = null;
                    List<LIMO_GetProgramCentreAgentList.LIMO_GetProgramCentreAgent> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetProgramCentreAgent(JsonConvert.DeserializeObject<LIMO_GetProgramCentreAgentRt>(_t.InputJson));

                        if (_result != null) {
                            if (_result.wMsg != "") {
                                _t.RtnMsg = _result.wMsg;
                                _rtnMsg = _result.wMsg;
                            } else {
                                _rtnList = _result.Data;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LIMO_GetProgramCentreAgentList), __testresultlist);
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
        public void SetExpTran_UpdateTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetExpTran_Update")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetExpTran_Update").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_ExpTranUpdate _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetExpTran_Update(JsonConvert.DeserializeObject<LIMO_SetExpTranUpdateRt>(_t.InputJson));

                                if (_rtnList != null) {
                                    if (_rtnList.wMsg != "") {
                                        _t.RtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                    } else {
                                        _t.RtnMsg = "OK";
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
        public void SetProcessLimoOrderTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetProcessLimoOrder")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetProcessLimoOrder").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    WsMsg _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetProcessLimoOrder(JsonConvert.DeserializeObject<LIMO_SetProcessLimoOrderRt>(_t.InputJson));
                                if (_rtnList != null) {
                                    if (_rtnList.wMsg != "") {
                                        _t.RtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                    } else {
                                        _t.RtnMsg = "OK";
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
        public void SyncExpenseTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SyncExpense")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SyncExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    LIMO_ExpenSync _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SyncExpense(JsonConvert.DeserializeObject<LIMO_SetExpRt>(_t.InputJson));

                                if (_rtnList != null) {
                                    if (_rtnList.wMsg != "") {
                                        _t.RtnMsg = _rtnList.wMsg;
                                        _rtnMsg = _rtnList.wMsg;
                                    } else {
                                        _t.RtnMsg = "OK";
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

        //[Test()]
        //public void GetCiscoActionHistoryTest() {
        //    if (__testCaseList.Any(x => x.FunctionName == "GetCiscoActionHistory")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCiscoActionHistory").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string errMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetCiscoActionHistoryResult> _rtnList = null;
        //            try {
        //                if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
        //                    _rtnList = __info.GetCiscoActionHistory(JsonConvert.DeserializeObject<GetCiscoActionHistoryModel>(_t.InputJson)).Content.data_list;

        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCallerInfoResultModel), __testresultlist);
        //                //__testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    errMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            } catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //                //__testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                errMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(errMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into qa.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //        Assert.Fail(msg);
        //    }
        //}

        /*
        [Test()]
        public void AgentSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "AgentSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_AgentInfo _rtnList = __info.AgentSummary(JsonConvert.DeserializeObject<LIMO_GetAgentRt>(_t.InputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustomerProfileTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerProfile").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_CustomerProfileList _rtnList = __info.GetCustomerProfile(JsonConvert.DeserializeObject<LIMO_GetCustomerProfileRt>(_t.InputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustomerProfileByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerProfileByAgentCodeIn").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_CustomerProfileByAgentCodeInList _rtnList = __info.GetCustomerProfileByAgentCodeIn(JsonConvert.DeserializeObject<LIMO_GetCustomerProfileByAgentCodeInRt>(_t.InputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustomerDailyRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerDailyRolling").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_CustomerDailyRollingList _rtnList = __info.GetCustomerDailyRolling(JsonConvert.DeserializeObject<LIMO_GetCustomerDailyRollingRt>(_t.InputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetPointCommInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetPointCommInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_GetPointCommInfoList _rtnList = __info.GetPointCommInfo(JsonConvert.DeserializeObject<LIMO_GetPointCommInfoRt>(_t.InputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetLimoOrderMaxUpdDtTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetLimoOrderMaxUpdDt").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_GetLimoOrderMaxUpdDt _rtnList = __info.GetLimoOrderMaxUpdDt();
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

          
         */

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}