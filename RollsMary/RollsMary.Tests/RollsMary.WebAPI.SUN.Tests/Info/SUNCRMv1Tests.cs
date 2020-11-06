using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Models;
using RollsMary.Share.Global.Constants;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;
using WebAPITestModel = RollsMary.Data.RequestModels.WebApi.WebAPITestModel;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class SUNCRMv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSUNCRMController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_CRM");
                }

                if (__info == null)
                    __info = new ApiSUNCRMController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void Get_credit_datasetTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "Get_credit_dataset")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "Get_credit_dataset").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<credit_dataset> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.Get_credit_dataset(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(credit_dataset), __testresultlist);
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
        public void Get_credit_preset_datasetTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "Get_credit_preset_dataset")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "Get_credit_preset_dataset").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<credit_preset_dataset> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.Get_credit_preset_dataset(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(credit_preset_dataset), __testresultlist);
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
        public void GetAgentActivityDateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentActivityDate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentActivityDate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentActivityDateModel _result = null;
                    List<AgentActivityDateModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentActivityDate(token, rt.pUsrId, rt.pAgentCodeIn, rt.pDate.GetValueOrDefault());
                        _rtnList = new List<AgentActivityDateModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentActivityDateModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentActivityDateModel), __testresultlist);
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
        public void GetAgentCheckinTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCheckin")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckin").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCheckinModel _result = null;
                    List<AgentCheckinModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCheckin(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentCheckinModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentCheckinModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCheckinModel), __testresultlist);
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
        public void GetAgentCheckinActivitiesTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCheckinActivities")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckinActivities").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCheckinActivitiesModel _result = null;
                    List<AgentCheckinActivitiesModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCheckinActivities(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentCheckinActivitiesModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentCheckinActivitiesModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCheckinActivitiesModel), __testresultlist);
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
        public void GetAgentcodeinTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentcodein")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentcodein").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentcodeInLstModel _result = null;
                    List<AgentcodeInLstModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentcodein(token, rt.pUsrId, rt.pIsAllowWildcardSearch);
                        _rtnList = new List<AgentcodeInLstModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                // _result = new AgentcodeInLstModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentcodeInLstModel), __testresultlist);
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
        public void GetAgentCommentTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentComment")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentComment").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCommentModel _result = null;
                    List<AgentCommentModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentComment(token, rt.pUsrId, rt.pAgentCodeIn, rt.pType);
                        _rtnList = new List<AgentCommentModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentCommentModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCommentModel), __testresultlist);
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
        public void GetAgentComplexSMSTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentComplexSMS")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentComplexSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentComplexSMSModel _result = null;
                    List<AgentComplexSMSModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentComplexSMS(token, rt.pUsrId, rt.pAgentCodeIn, rt.pDateOption);
                        _rtnList = new List<AgentComplexSMSModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                //_result = new AgentComplexSMSModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentComplexSMSModel), __testresultlist);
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
        public void GetAgentCreditTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCredit")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCreditModel _result = null;
                    List<AgentCreditModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCredit(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentCreditModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentCreditModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCreditModel), __testresultlist);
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
        public void GetAgentCreditHistoryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCreditHistory")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditHistory").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetAgentCreditHistoryModel _result = null;
                    List<GetAgentCreditHistoryModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCreditHistory(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<GetAgentCreditHistoryModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new GetAgentCreditHistoryModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentCreditHistoryModel), __testresultlist);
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
        public void GetAgentCreditV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCreditV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCreditV2Model _result = null;
                    List<AgentCreditV2Model> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCreditV2(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentCreditV2Model>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentCreditV2Model();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCreditV2Model), __testresultlist);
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
        public void GetAgentExpensesTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentExpenses")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentExpenses").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentExpensesModel _result = null;
                    List<AgentExpensesModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentExpenses(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentExpensesModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentExpensesModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentExpensesModel), __testresultlist);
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
        public void GetAgentFavoriteVIPHotelTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentFavoriteVIPHotel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFavoriteVIPHotel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentFavoriteVIPHotelModel _result = null;
                    List<AgentFavoriteVIPHotelModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentFavoriteVIPHotel(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentFavoriteVIPHotelModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentFavoriteVIPHotelModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentFavoriteVIPHotelModel), __testresultlist);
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
        public void GetAgentFundFlowSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentFundFlowSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFundFlowSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentFundFlowSummaryModel _result = null;
                    List<AgentFundFlowSummaryModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentFundFlowSummary(token, rt.pUsrId, rt.pAgentCodeIn, rt.pMonth);
                        _rtnList = new List<AgentFundFlowSummaryModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentFundFlowSummaryModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentFundFlowSummaryModel), __testresultlist);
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
        public void GetAgentGamingProductsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentGamingProducts")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentGamingProducts").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetAgentGamingProductsModel _result = null;
                    List<GetAgentGamingProductsModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentGamingProducts(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<GetAgentGamingProductsModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new GetAgentGamingProductsModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentGamingProductsModel), __testresultlist);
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
        public void GetAgentGamingProductsV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentGamingProductsV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentGamingProductsV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetAgentGamingProductsV2Model _result = null;
                    List<GetAgentGamingProductsV2Model> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentGamingProductsV2(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<GetAgentGamingProductsV2Model>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new GetAgentGamingProductsV2Model();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentGamingProductsV2Model), __testresultlist);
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
        public void GetAgentImageTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentImage")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentImage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentImageModel _result = null;
                    List<AgentImageModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentImage(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentImageModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentImageModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentImageModel), __testresultlist);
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
        public void GetAgentLastActivityTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLastActivity")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLastActivity").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentLastActivityModel _result = null;
                    List<AgentLastActivityModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentLastActivity(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentLastActivityModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentLastActivityModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentLastActivityModel), __testresultlist);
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
        public void GetAgentListForSMSTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentListForSMS")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentListForSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentListForSMSModel _result = null;
                    List<AgentListForSMSModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentListForSMS(token, rt.pUsrId, rt.pSearchKeyword);
                        _rtnList = new List<AgentListForSMSModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                //_result = new AgentListForSMSModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentListForSMSModel), __testresultlist);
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
        public void GetAgentMeetUpTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMeetUp")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMeetUp").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentMeetUpModel _result = null;
                    List<AgentMeetUpModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMeetUp(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentMeetUpModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentMeetUpModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentMeetUpModel), __testresultlist);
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
        public void GetAgentPerformanceTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPerformance")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPerformance").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPerformanceModel _result = null;
                    List<AgentPerformanceModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPerformance(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentPerformanceModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentPerformanceModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPerformanceModel), __testresultlist);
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
        public void GetAgentPerformanceV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPerformanceV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPerformanceV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPerformanceV2Model _result = null;
                    List<AgentPerformanceV2Model> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPerformanceV2(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentPerformanceV2Model>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentPerformanceV2Model();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPerformanceV2Model), __testresultlist);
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
        public void GetAgentPreferenceAndInterestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPreferenceAndInterest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPreferenceAndInterest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPreferenceAndInterestModel _result = null;
                    List<AgentPreferenceAndInterestModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPreferenceAndInterest(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentPreferenceAndInterestModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentPreferenceAndInterestModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPreferenceAndInterestModel), __testresultlist);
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
        public void GetAgentPreferenceAndInterestV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPreferenceAndInterestV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPreferenceAndInterestV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPreferenceAndInterestV2Model _result = null;
                    List<AgentPreferenceAndInterestV2Model> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPreferenceAndInterestV2(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentPreferenceAndInterestV2Model>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentPreferenceAndInterestV2Model();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPreferenceAndInterestV2Model), __testresultlist);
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
        public void GetAgentProfileTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentProfile")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentProfile").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetAgentProfileModel _result = null;
                    List<GetAgentProfileModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentProfile(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<GetAgentProfileModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new GetAgentProfileModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentProfileModel), __testresultlist);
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
        public void GetAgentSavingHistoryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSavingHistory")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSavingHistory").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSavingHistoryModel _result = null;
                    List<AgentSavingHistoryModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSavingHistory(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentSavingHistoryModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentSavingHistoryModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSavingHistoryModel), __testresultlist);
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
        public void GetAgentSavingHistoryV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSavingHistoryV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSavingHistoryV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    int pTotalPageNum = 0;
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSavingHistoryV2Model _result = null;
                    List<AgentSavingHistoryV2Model> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSavingHistoryV2(token, rt.pUsrId, rt.pAgentCodeIn, rt.pCutOffDate, pTotalPageNum);
                        _rtnList = new List<AgentSavingHistoryV2Model>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentSavingHistoryV2Model();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSavingHistoryV2Model), __testresultlist);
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
        public void GetAgentScheduleTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSchedule")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSchedule").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentScheduleModel _result = null;
                    List<AgentScheduleModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSchedule(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentScheduleModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentScheduleModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentScheduleModel), __testresultlist);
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
        public void GetAgentScheduleByDateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentScheduleByDate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentScheduleByDate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentScheduleByDateModel _result = null;
                    List<AgentScheduleByDateModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentScheduleByDate(token, rt.pUsrId, rt.pAgentCodeIn, rt.pFromDate, rt.pToDate);
                        _rtnList = new List<AgentScheduleByDateModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentScheduleByDateModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentScheduleByDateModel), __testresultlist);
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
        public void GetAgentShoppingRecordTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentShoppingRecord")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentShoppingRecord").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentShoppingRecordModel _result = null;
                    List<AgentShoppingRecordModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentShoppingRecord(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentShoppingRecordModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentShoppingRecordModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentShoppingRecordModel), __testresultlist);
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
        public void GetAgentTreeViewTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentTreeView")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTreeView").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentTreeViewModel _result = null;
                    List<AgentTreeViewModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentTreeView(token, rt.pUsrId, rt.pAgentCodeIn);
                        _rtnList = new List<AgentTreeViewModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new AgentTreeViewModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentTreeViewModel), __testresultlist);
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
        public void Getcheckin_status_tagsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "Getcheckin_status_tags")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "Getcheckin_status_tags").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<checkin_status_tags> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.Getcheckin_status_tags(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(checkin_status_tags), __testresultlist);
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
        public void GetEventTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetEvent")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEvent").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetEventRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetEvent(JsonConvert.DeserializeObject<GetEventRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetEventRp), __testresultlist);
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
        public void GetGiftTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetGift")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetGift").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetGiftRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetGift(JsonConvert.DeserializeObject<GetGiftRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetGiftRp), __testresultlist);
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
        public void GetGiftOptionListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetGiftOptionList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetGiftOptionList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetGiftOptionListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetGiftOptionList();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetGiftOptionListRp), __testresultlist);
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
        public void GetIsAgentFollowTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetIsAgentFollow")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIsAgentFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    string token = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    IsAgentFollowModel _result = null;
                    List<IsAgentFollowModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetIsAgentFollow(token, rt.pUsrId, rt.pADAccount, rt.pAgentCodeIn);
                        _rtnList = new List<IsAgentFollowModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                //_result = new IsAgentFollowModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(IsAgentFollowModel), __testresultlist);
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
        public void Getmonthly_rolling_listTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "Getmonthly_rolling_list")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "Getmonthly_rolling_list").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<monthly_rolling_list> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.Getmonthly_rolling_list(rt.pAgentCodeIn, rt.pAgentTypeAP);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(monthly_rolling_list), __testresultlist);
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
        public void Getproduct_detail_datasetTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "Getproduct_detail_dataset")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "Getproduct_detail_dataset").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<product_detail_dataset> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.Getproduct_detail_dataset(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(product_detail_dataset), __testresultlist);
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
        public void GetUsrTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetUsr")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsr").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetUsrModel _result = null;
                    List<GetUsrModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetUsr(rt.pActionCode, rt.pADAccount, rt.pAgentCodeIn);
                        _rtnList = new List<GetUsrModel>();
                        if (_result != null) {
                            if (_result.Code == "01") {
                                _result = new GetUsrModel();
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList.Add(_result);
                            } else if (_result.Message != null) {
                                _t.wRtnMsg = _result.Message;
                                _rtnMsg = _result.Message;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong parameter.";
                                _rtnMsg = "Wrong parameter.";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetUsrModel), __testresultlist);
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
        public void SUNCRM_GetAgentCheckinActivitiesTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCheckinActivities")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckinActivities").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCheckinActivitiesResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCheckinActivities(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCheckinActivitiesResult), __testresultlist);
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
        public void SUNCRM_GetAgentCheckinActivitiesDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCheckinActivitiesDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckinActivitiesDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCheckinActivitiesDtl(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCheckinActivitiesDtlResult), __testresultlist);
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
        public void SUNCRM_GetAgentCreditTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCredit")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCredit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCreditResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCredit(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCreditResult), __testresultlist);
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
        public void SUNCRM_GetAgentCredit_tagsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCredit_tags")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCredit_tags").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCredit_tagsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCredit_tags(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCredit_tagsResult), __testresultlist);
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
        public void SUNCRM_GetAgentMeetUpV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentMeetUpV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUpV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentMeetUpV2Result> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentMeetUpV2(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentMeetUpV2Result), __testresultlist);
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
        public void SUNCRM_GetAgentPreferenceAndInterestV2_DetailsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Details")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Details").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterestV2_Details(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult), __testresultlist);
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
        public void SUNCRM_GetAgentPreferenceAndInterestV2_MasterTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Master")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Master").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterestV2_Master();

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult), __testresultlist);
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
        public void SUNCRM_GetCRMContactTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetCRMContact")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetCRMContact").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetCRMContactResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetCRMContact(rt.pAgentCodeIn);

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetCRMContactResult), __testresultlist);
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
        public void GetactivitiestagTest() {
            //Add lst without sp
        }

        [Test()]
        public void Getcapital_remarkTest() {
            //Add lst without sp
        }

        [Test()]
        public void Getcredit_tagsTest() {
            //Add lst without sp
        }

        [Test()]
        public void GetLastSixMonthsProductDetailTest() {
            //Add lst without sp
        }

        [Test()]
        public void GetPastProductDetailTest() {
            //Add lst without sp
        }

        [Test()]
        public void Getproduct_datasetTest() {
            //Add lst without sp
        }

        [Test()]
        public void GetVersionTest() {
            //Get version
        }

        [Test()]
        public void GetAgentListForSMSFollowUserTest() {
            //without sp
        }

        [Test()]
        public void GetAgentListForSMSLabelTest() {
            //without sp
        }

        [Test()]
        public void GetAgentListForSMSModelTest() {
            //without sp
        }

        [Test()]
        public void GetAgentListForSMSModel_CREDITTest() {
            //without sp
        }

        [Test()]
        public void GetAgentListForSMSModel_SAVINGTest() {
            //without sp
        }

        [Test()]
        public void GetAgentListForSMSTotalSavingAmountTest() {
            //without sp
        }

        [Test()]
        public void GetAgentListForSMSTotalSavingAmountHKDTest() {
            //without sp
        }

        [Test()]
        public void Getcommission_condition_tagsTest() {
            //without sp
        }

        [Test()]
        public void Getcommission_condition_tags_V2Test() {
            //without sp
        }

        /*
        [Test()]
        public void GetEAgentMDCompInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetEAgentMDCompInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDCompInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetEAgentMDCompInfoResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetEAgentMDCompInfo(rt.pRefRID);
                        }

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetEAgentMDCompInfoResult), __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
        */

        /*
        [Test()]
        public void GetEAgentMDLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetEAgentMDLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetEAgentMDLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetEAgentMDLst(rt.pAgentCodeIn);
                        }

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetEAgentMDLstResult), __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
        */

        [Test()]
        public void SetUserEnquiryLogTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetUserEnquiryLog")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUserEnquiryLog").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    int _rtnList = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                __info.SetUserEnquiryLog(UserEnquiryType.USER, rt.pPageName, rt.pActionType, rt.pActionDesc);
                                // no return, no message, don't know how to check
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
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

        /*
        [Test()]
        public void GetEAgentMDOtherInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetEAgentMDOtherInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDOtherInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetEAgentMDOtherInfoResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetEAgentMDOtherInfo(rt.pRefRID);
                        }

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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetEAgentMDOtherInfoResult), __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
        */

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}