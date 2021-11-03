using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SC.Controllers.V1;
using RollsMary.WebAPI.SC.DataContext.ApiSCDataContext;
using RollsMary.WebAPI.SC.DataContext.RequestModel;
using RollsMary.WebAPI.SC.Models;
using RollsMary.WebAPI.SC.Models.RequestModel;
using RollsMary.WebAPI.SC.Models.ResponseModel;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;
using WebAPITestModel = RollsMary.Data.RequestModels.WebApi.WebAPITestModel;

namespace RollsMary.WebAPI.SC.Info.Tests {
    [TestFixture()]
    public class SCv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSCController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("CRM");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SC");
                }

                if (__info == null)
                    __info = new ApiSCController();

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
        public void GetAdviceTypeTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAdviceType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAdviceType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetAdviceTypeRtn _result = null;
                    List<SC_AdviceTypeList_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAdviceType(JsonConvert.DeserializeObject<SC_GetAdviceTypeRt>(_t.InputJson));
                        _rtnList = new List<SC_AdviceTypeList_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetAdviceTypeRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.Type_data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetAdviceTypeRtn), __testresultlist);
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
        public void GetAgentInfoTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetAgentInfo _result = null;
                    List<SC_GetAgentInfo> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInfo(JsonConvert.DeserializeObject<SC_GetAgentInfoRt>(_t.InputJson));
                        _rtnList = new List<SC_GetAgentInfo>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetAgentInfo();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetAgentInfo), __testresultlist);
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
        public void GetAgentTelLstTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentTelLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentTelLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetAgentTelLstRp _result = null;
                    List<AgentTelInfo> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentTelLst(JsonConvert.DeserializeObject<SC_GetAgentTelLstRt>(_t.InputJson));
                        _rtnList = new List<AgentTelInfo>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetAgentTelLstRp();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.wList;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetAgentTelLstRp), __testresultlist);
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
        public void GetBTMRequestTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetBTMRequest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetBTMRequest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetBTMRequestData> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetBTMRequest(JsonConvert.DeserializeObject<SC_GetBTMRequestRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) { // success or token expired
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMsg != null) {
                                if (_rtnList.Content.wMsg == "token expired") {
                                    _t.RtnMsg = "OK";
                                    _rtnMsg = "OK";
                                } else {
                                    _t.RtnMsg = _rtnList.Content.wMsg;
                                    _rtnMsg = _rtnList.Content.wMsg;
                                    _rtnList = null;
                                }
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBTMRequestData), __testresultlist);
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
        public void GetCompanyListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCompanyList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCompanyList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetCompanyListRtn _result = null;
                    List<SC_GetCompanyList_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCompanyList(JsonConvert.DeserializeObject<SC_GetCompanyListRt>(_t.InputJson));
                        _rtnList = new List<SC_GetCompanyList_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetCompanyListRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetCompanyListRtn), __testresultlist);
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
        public void GetCompanyListV2Test() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCompanyListV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCompanyListV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SC_GetCompanyLstV2Rp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCompanyListV2(JsonConvert.DeserializeObject<SC_GetCompanyLstV2Rt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMsg != null) {
                                _t.RtnMsg = _rtnList.Content.wMsg;
                                _rtnMsg = _rtnList.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetCompanyLstV2Rp), __testresultlist);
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
        public void GetComplaintAndFollowTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetComplaintAndFollow")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetComplaintAndFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetComplaintAndFollowRtn _result = null;
                    List<GetComplaintAndFollowRtn> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetComplaintAndFollow(JsonConvert.DeserializeObject<SC_GetComplaintRt>(_t.InputJson));
                        _rtnList = new List<GetComplaintAndFollowRtn>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new GetComplaintAndFollowRtn();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetComplaintAndFollowRtn), __testresultlist);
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
        public void GetComplaintTypeAndChannelTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetComplaintTypeAndChannel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetComplaintTypeAndChannel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetComplaintTypeAndChannelRtn _result = null;
                    List<SC_GetComplaintTypeAndChannel_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetComplaintTypeAndChannel(JsonConvert.DeserializeObject<SC_GetComplaintTypeAndChannelRt>(_t.InputJson));
                        _rtnList = new List<SC_GetComplaintTypeAndChannel_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetComplaintTypeAndChannelRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetComplaintTypeAndChannelRtn), __testresultlist);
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
        public void GetCompPerformanceInfoTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCompPerformanceInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCompPerformanceInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetCompPerformanceInfoRtn _result = null;
                    List<SC_GetCompPerformanceInfoData> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCompPerformanceInfo(rt.pYearMth);
                        _rtnList = new List<SC_GetCompPerformanceInfoData>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetCompPerformanceInfoRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.wData;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetCompPerformanceInfoRtn), __testresultlist);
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
        public void GetCompPerformanceInfoOverviewTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCompPerformanceInfoOverview")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCompPerformanceInfoOverview").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetCompPerformanceInfoOverviewRtn _result = null;
                    List<SC_GetCompPerformanceInfoOverviewData> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCompPerformanceInfoOverview(rt.pYearMth);
                        _rtnList = new List<SC_GetCompPerformanceInfoOverviewData>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetCompPerformanceInfoOverviewRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.wData;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetCompPerformanceInfoOverviewRtn), __testresultlist);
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
        public void GetCustomerListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCustomerList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustomerList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SC_GetCustomerLstRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCustomerList(JsonConvert.DeserializeObject<SC_GetCustomerLstRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMsg != null) {
                                _t.RtnMsg = _rtnList.Content.wMsg;
                                _rtnMsg = _rtnList.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetCustomerLstRp), __testresultlist);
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
        public void GetDepartmentTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetDepartment")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetDepartment").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetDepartmentRtn _result = null;
                    List<SC_GetDepartment_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetDepartment(JsonConvert.DeserializeObject<SC_GetDepartmentRt>(_t.InputJson));
                        _rtnList = new List<SC_GetDepartment_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetDepartmentRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetDepartmentRtn), __testresultlist);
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
        public void GetGrpAdviceAndReqTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetGrpAdviceAndReq")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetGrpAdviceAndReq").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetGrpAdviceAndReqRtn _result = null;
                    List<GetGrpAdviceAndReqRtn> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetGrpAdviceAndReq(JsonConvert.DeserializeObject<SC_GetAdviceAndReqRt>(_t.InputJson));
                        _rtnList = new List<GetGrpAdviceAndReqRtn>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new GetGrpAdviceAndReqRtn();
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetGrpAdviceAndReqRtn), __testresultlist);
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
        public void GetRequestIDRemainTimeTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRequestIDRemainTime")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRequestIDRemainTime").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetRequestIDRemainTime _result = null;
                    List<SC_GetRequestIDRemainTime> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetRequestIDRemainTime(JsonConvert.DeserializeObject<SC_GetRequestIDRemainTimeRt>(_t.InputJson));
                        _rtnList = new List<SC_GetRequestIDRemainTime>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetRequestIDRemainTime();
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
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetRequestIDRemainTime), __testresultlist);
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
                    SC_GetServiceCounterRtn _result = null;
                    List<SC_GetServiceCounter_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetServiceCounter(JsonConvert.DeserializeObject<SC_GetServiceCounterRt>(_t.InputJson));
                        _rtnList = new List<SC_GetServiceCounter_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetServiceCounterRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetServiceCounterRtn), __testresultlist);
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
        public void GetTaskSheetTypeTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetTaskSheetType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTaskSheetType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetTaskSheetTypeRtn _result = null;
                    List<SC_TaskSheetTypeList_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetTaskSheetType(JsonConvert.DeserializeObject<SC_GetTaskSheetTypeRt>(_t.InputJson));
                        _rtnList = new List<SC_TaskSheetTypeList_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetTaskSheetTypeRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.Type_data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetTaskSheetTypeRtn), __testresultlist);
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
        public void GetUserListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetUserList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetUserList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetUserListRtn _result = null;
                    List<SC_GetUserList_Data> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetUserList(JsonConvert.DeserializeObject<SC_GetUserListRt>(_t.InputJson));
                        _rtnList = new List<SC_GetUserList_Data>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetUserListRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.data;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetUserListRtn), __testresultlist);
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
        public void SUN_GetAllowTransferLocationTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUN_GetAllowTransferLocation")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUN_GetAllowTransferLocation").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUN_GetAllowTransferLocationRp _result = null;
                    List<DataContext.ApiSCDataContext.SUN_GetAllowTransferLocationResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.SUN_GetAllowTransferLocation(JsonConvert.DeserializeObject<SUN_GetAllowTransferLocationRt>(_t.InputJson));

                        _rtnList = new List<DataContext.ApiSCDataContext.SUN_GetAllowTransferLocationResult>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetUserListRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.wLst;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUN_GetAllowTransferLocationRp), __testresultlist);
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
        public void SUN_GetTransferPreviewTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUN_GetTransferPreview")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUN_GetTransferPreview").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUN_GetTransferPreviewRp _result = null;
                    List<DataContext.ApiSCDataContext.SUN_GetTransferPreviewResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _result = __info.SUN_GetTransferPreview(JsonConvert.DeserializeObject<SetRequest>(_t.InputJson));

                        _rtnList = new List<DataContext.ApiSCDataContext.SUN_GetTransferPreviewResult>();
                        if (_result != null) {
                            if (_result.wSuccess == true) {
                                //_result = new SC_GetUserListRtn();
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _result.wLst;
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

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(DataContext.ApiSCDataContext.SUN_GetTransferPreviewResult), __testresultlist);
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
        public void SC_PrintQRCode_PitTest() {
            //if (__testCaseList.Any(x => x.FunctionName == "SC_PrintQRCode_Pit")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SC_PrintQRCode_Pit").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        WsMsg _rtnList = null;
            //        try {
            //            if (Func.IsSetUnitTestCase(_t.Type)) {
            //                using (TransactionScope scope = new TransactionScope()) {
            //                    _rtnList = __info.SC_PrintQRCode_Pit(JsonConvert.DeserializeObject<SC_PrintQRCode_PitRt>(_t.InputJson));
            //                    if (_rtnList != null) {
            //                        if (_rtnList.wSuccess == true) {
            //                            _t.RtnMsg = "OK";
            //                            _rtnMsg = "OK";
            //                        } else if (_rtnList.wMsg != null) {
            //                            _t.RtnMsg = _rtnList.wMsg;
            //                            _rtnMsg = _rtnList.wMsg;
            //                            _rtnList = null;
            //                        } else {
            //                            _t.RtnMsg = "Wrong Parameter";
            //                            _rtnMsg = "Wrong Parameter";
            //                            _rtnList = null;
            //                        }
            //                    }
            //                }
            //            }
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(rtnMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void CheckAgentPointTest() {
            if (__testCaseList.Any(x => x.FunctionName == "CheckAgentPoint")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "CheckAgentPoint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();                                     
                    SC_CheckAgentPointRp _rtnList = null;
                    JsonResult<SC_CheckAgentPointRp> _rtnLst = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnLst = __info.CheckAgentPoint(JsonConvert.DeserializeObject<SC_CheckAgentPointRt>(_t.InputJson));

                        if (_rtnLst != null) {
                            _t.RtnErrCode = System.Convert.ToInt32(_rtnLst.Content.wCode);
                            if (_rtnLst.Content.wCode != 0) {
                                _t.RtnMsg = _rtnLst.Content.wMessage;
                                _rtnMsg = _rtnLst.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _rtnList = _rtnLst.Content;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_CheckAgentPointRp), __testresultlist);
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
        public void CheckExpenseTest() {
            if (__testCaseList.Any(x => x.FunctionName == "CheckExpense")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "CheckExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_CheckExpenseRp _rtnList = null;
                    JsonResult<SC_CheckExpenseRp> _rtnLst = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnLst = __info.CheckExpense(JsonConvert.DeserializeObject<SC_CheckExpenseRt>(_t.InputJson));

                        if (_rtnLst != null) {
                            _t.RtnErrCode = System.Convert.ToInt32(_rtnLst.Content.wCode);
                            if (_rtnLst.Content.wCode != 1 && _rtnLst.Content.wCode != 1000) {
                                _t.RtnMsg = _rtnLst.Content.wMessage;
                                _rtnMsg = _rtnLst.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _rtnList = _rtnLst.Content;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_CheckExpenseRt), __testresultlist);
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
        public void GetAgentInfoByQRTest() {
            // Teminated: alway expired within 120 sec
            //if (__testCaseList.Any(x => x.FunctionName == "GetAgentInfoByQR")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentInfoByQR").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string errMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        JsonResult<SC_GetAgentInfoByQRRp> _rtnLst = null;
            //        object _rtnList = null;
            //        try {
            //            if (Func.IsUnitTestCase(_t.Type))
            //                _rtnLst = __info.GetAgentInfoByQR(JsonConvert.DeserializeObject<GetAgentInfoByQRRt>(_t.InputJson));

            //            if (_rtnLst != null) {
            //                _t.RtnErrCode = System.Convert.ToInt32(_rtnLst.Content.wCode);
            //                if (_rtnLst.Content.wCode != 0) {
            //                    _t.RtnMsg = _rtnLst.Content.wMessage;
            //                    _rtnMsg = _rtnLst.Content.wMessage;
            //                    _rtnLst = null;
            //                } else {
            //                    _rtnList = _rtnLst.Content;
            //                    _t.RtnMsg = "OK";
            //                    _rtnMsg = "OK";
            //                }
            //            }

            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetAgentInfoByQRRp), __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            TestResult = "Fail";
            //            errMsg = _testResultDtlModel.wTestResultMessage;
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(errMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void SUNPOS_GetAgentInfoByQRTest() {
            // Teminated: alway expired within 120 sec
            //if (__testCaseList.Any(x => x.FunctionName == "SUNPOS_GetAgentInfoByQR")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNPOS_GetAgentInfoByQR").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string errMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        JsonResult<SUNPOS_GetAgentInfoByQRRp> _rtnLst = null;
            //        object _rtnList = null;
            //        try {
            //            if (Func.IsUnitTestCase(_t.Type))
            //                _rtnLst = __info.SUNPOS_GetAgentInfoByQR(JsonConvert.DeserializeObject<SUNPOS_GetAgentInfoByQRRt>(_t.InputJson));

            //            if (_rtnLst != null) {                            
            //                if (_rtnLst.Content.wMsgNo != 0) {
            //                    _t.RtnMsg = _rtnLst.Content.wMsg;
            //                    _rtnMsg = _rtnLst.Content.wMsg;
            //                    _rtnLst = null;
            //                } else {
            //                    _rtnList = _rtnLst.Content;
            //                    _t.RtnMsg = "OK";
            //                    _rtnMsg = "OK";
            //                }
            //            }

            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNPOS_GetAgentInfoByQRResult), __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            TestResult = "Fail";
            //            errMsg = _testResultDtlModel.wTestResultMessage;
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(errMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void SUNPOS_CheckExpenseTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNPOS_CheckExpense")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNPOS_CheckExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    JsonResult<SUNPOS_CheckExpenseRp> _rtnLst = null;
                    object _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnLst = __info.SUNPOS_CheckExpense(JsonConvert.DeserializeObject<SUNPOS_CheckExpenseRt>(_t.InputJson));

                        if (_rtnLst != null) {
                            if (_rtnLst.Content.wMsgNo != 0) {
                                _t.RtnMsg = _rtnLst.Content.wMsg;
                                _rtnMsg = _rtnLst.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _rtnList = _rtnLst.Content;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNPOS_GetCheckExpenseResult), __testresultlist);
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
        public void SUNPOS_CheckAgentPointTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNPOS_CheckAgentPoint")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNPOS_CheckAgentPoint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    JsonResult<SUNPOS_CheckAgentPointRp> _rtnLst = null;
                    object _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnLst = __info.SUNPOS_CheckAgentPoint(JsonConvert.DeserializeObject<SUNPOS_CheckAgentPointRt>(_t.InputJson));

                        if (_rtnLst != null) {
                            if (_rtnLst.Content.wMsgNo != 0) {
                                _t.RtnMsg = _rtnLst.Content.wMsg;
                                _rtnMsg = _rtnLst.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _rtnList = _rtnLst.Content;
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentPointExp_V2Result), __testresultlist);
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
        public void SetApiAuthLogTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetApiAuthLog")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetApiAuthLog").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SetApiAuthLogRp _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetApiAuthLog(JsonConvert.DeserializeObject<SetApiAuthLogRt>(_t.InputJson));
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

        [Test()]
        public void SetComplaintAndFollowTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetComplaintAndFollow")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetComplaintAndFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetComplaintAndFollowRtn _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetComplaintAndFollow(JsonConvert.DeserializeObject<SC_SetComplaintAndFollowRt>(_t.InputJson));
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

        [Test()]
        public void SetGrpAdviceAndReqTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetGrpAdviceAndReq")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetGrpAdviceAndReq").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetGrpAdviceAndReqRtn _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetGrpAdviceAndReq(JsonConvert.DeserializeObject<SC_SetGrpAdviceAndReqRt>(_t.InputJson));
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

        [Test()]
        public void SetRequestIDTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetRequestID")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetRequestID").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetRequestID _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetRequestID(_t.InputJson);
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

        [Test()]
        public void SetRequestIDV2Test() {
            if (__testCaseList.Any(x => x.FunctionName == "SetRequestIDV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetRequestIDV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetRequestIDV2 _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetRequestIDV2(JsonConvert.DeserializeObject<SetRequest>(_t.InputJson));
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

        [Test()]
        public void SetResetAgentLockTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetResetAgentLock")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetResetAgentLock").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetResetAgentLockRtn _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetResetAgentLock(_t.InputJson);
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

        [Test()]
        public void SetResetOTPTest() {
            /* Skip Test, Need DTC (SetTransferSMS) 
            if (__testCaseList.Any(x => x.FunctionName == "SetResetOTP")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetResetOTP").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetResetOTP _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetResetOTP(_t.InputJson);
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
            */
        }

        [Test()]
        public void SetVerifyAllPassTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetVerifyAllPass")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetVerifyAllPass").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetVerifyAllPass _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetVerifyAllPass(_t.InputJson);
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

        [Test()]
        public void SetVerifyAllPassV2Test() {
            if (__testCaseList.Any(x => x.FunctionName == "SetVerifyAllPassV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetVerifyAllPassV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetVerifyAllPass _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetVerifyAllPassV2(JsonConvert.DeserializeObject<SetVerifyAllPassLst>(_t.InputJson));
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

        [Test()]
        public void SetResetAgentLockV2Test() {
            if (__testCaseList.Any(x => x.FunctionName == "SetResetAgentLockV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetResetAgentLockV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetResetAgentLockRtn _result = null;
                    List<SC_SetResetAgentLockRtn> _rtnList = null;

                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _result = __info.SetResetAgentLockV2(JsonConvert.DeserializeObject<SC_SetResetAgentLockRt>(_t.InputJson));
                                if (_result != null) {
                                    _rtnList = new List<SC_SetResetAgentLockRtn>();
                                    _rtnList.Add(_result);
                                } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                                    _result = new SC_SetResetAgentLockRtn();
                                    _rtnList = new List<SC_SetResetAgentLockRtn>();
                                    _rtnList.Add(_result);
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
                        //__testresultlist.Add(_testResultDtlModel);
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
        public void SetVerifyAllPass_ExtTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetVerifyAllPass_Ext")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetVerifyAllPass_Ext").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_SetVerifyAllPass _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetVerifyAllPass_Ext(JsonConvert.DeserializeObject<SetVerifyAllPassLst_Ext>(_t.InputJson));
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