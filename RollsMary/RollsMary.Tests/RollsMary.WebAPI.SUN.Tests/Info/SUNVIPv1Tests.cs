using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DataContext.SUNVIPDataContext;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUNVIP;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;
using WebAPITestModel = RollsMary.Data.RequestModels.WebApi.WebAPITestModel;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class SUNVIPv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSUNVIPController __info = null;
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
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_VIP");
                }

                if (__info == null)
                    __info = new ApiSUNVIPController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void getDeptRoomOptionSetTest() {
            if (__testCaseList.Any(x => x.FunctionName == "getDeptRoomOptionSet")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "getDeptRoomOptionSet").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<getDeptRoomOptionSetRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.getDeptRoomOptionSet();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(getDeptRoomOptionSetRp), __testresultlist);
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
        public void getDeptRoomRequestEventListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "getDeptRoomRequestEventList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "getDeptRoomRequestEventList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<getDeptRoomRequestEventListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.getDeptRoomRequestEventList();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(getDeptRoomRequestEventListRp), __testresultlist);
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
        public void getDeptRoomRequestRecordListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "getDeptRoomRequestRecordList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "getDeptRoomRequestRecordList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<getDeptRoomRequestRecordListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.getDeptRoomRequestRecordList(JsonConvert.DeserializeObject<getDeptRoomRequestRecordListRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(getDeptRoomRequestRecordListRp), __testresultlist);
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
        public void GetTipsOptionListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetTipsOptionList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTipsOptionList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetTipsOptionListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetTipsOptionList();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTipsOptionListRp), __testresultlist);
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
        public void GetTipsTranFilterTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetTipsTranFilter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTipsTranFilter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetTipsTranFilterRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetTipsTranFilter(JsonConvert.DeserializeObject<GetTipsTranFilterRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTipsTranFilterRp), __testresultlist);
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
        public void GetVIPInTouchOptionSetTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetVIPInTouchOptionSet")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetVIPInTouchOptionSet").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetVIPInTouchOptionSetListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetVIPInTouchOptionSet();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVIPInTouchOptionSetListRp), __testresultlist);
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
        public void getVIPLiveCompStageListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "getVIPLiveCompStageList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "getVIPLiveCompStageList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<getVIPLiveCompStageListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.getVIPLiveCompStageList(JsonConvert.DeserializeObject<getVIPLiveCompStageListRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(getVIPLiveCompStageListRp), __testresultlist);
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
        public void GetVIPLiveOnSiteRollTranListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetVIPLiveOnSiteRollTranList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetVIPLiveOnSiteRollTranList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetVIPLiveOnSiteRollTranListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetVIPLiveOnSiteRollTranList(JsonConvert.DeserializeObject<GetVIPLiveOnSiteRollTranListRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVIPLiveOnSiteRollTranListRp), __testresultlist);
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

        //    [Test()]
        //    public void GetVIPLiveOnSiteRollTranList_AgentFollowTest {
        //        private method
        //    }

        //    [Test()]
        //    public void GetVIPLiveOnSiteRollTranList_LabelTest {
        //        private method
        //    }

        [Test()]
        public void GetVIPLiveStaffMonitorListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetVIPLiveStaffMonitorList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetVIPLiveStaffMonitorList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<getVIPLiveStaffMonitorListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetVIPLiveStaffMonitorList(JsonConvert.DeserializeObject<getVIPLiveStaffMonitorListRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(getVIPLiveStaffMonitorListRp), __testresultlist);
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
        public void GetTouchOptionTest() {
            //add with no sp
        }

        [Test()]
        public void GetVIPRealTimeWorkOptionSetTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetVIPRealTimeWorkOptionSet")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetVIPRealTimeWorkOptionSet").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetVIPRealTimeWorkOptionSetRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetVIPRealTimeWorkOptionSet();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVIPRealTimeWorkOptionSetRp), __testresultlist);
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
        public void getVIPRealTimeWorkRecordListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "getVIPRealTimeWorkRecordList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "getVIPRealTimeWorkRecordList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<getVIPRealTimeWorkRecordListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.getVIPRealTimeWorkRecordList(JsonConvert.DeserializeObject<getVIPRealTimeWorkRecordListRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(getVIPRealTimeWorkRecordListRp), __testresultlist);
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
        public void GetVIPRollTranInTouchListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetVIPRollTranInTouchList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetVIPRollTranInTouchList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetVIPRollTranInTouchListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetVIPRollTranInTouchList(JsonConvert.DeserializeObject<GetVIPRollTranInTouchListRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content.wLst; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVIPRollTranInTouchListRp), __testresultlist);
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
        public void getVIPServiceRecordListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "getVIPServiceRecordList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "getVIPServiceRecordList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetVIPServiceRecordByUsrRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.getVIPServiceRecordList(JsonConvert.DeserializeObject<GetVIPServiceRecordByUsrRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVIPServiceRecordByUsrRp), __testresultlist);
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
        public void GetVIPServicesOptionSetTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetVIPServicesOptionSet")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetVIPServicesOptionSet").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetVIPServicesOptionSetRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetVIPServicesOptionSet();

                        if (_rtnList != null) {
                            if (_rtnList.Content.wSuccess == true) {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.RtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVIPServicesOptionSetRp), __testresultlist);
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
        public void SUNMD_GetVIPLiveOnSiteRollTranListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPLiveOnSiteRollTranList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPLiveOnSiteRollTranList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPLiveOnSiteRollTranListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPLiveOnSiteRollTranList(rt.pCompNo, rt.pUsrID, rt.pRollTranNo);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPLiveOnSiteRollTranListResult), __testresultlist);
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
        public void SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow(rt.pCompNo, rt.pUsrID, rt.pRollTranNo);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult), __testresultlist);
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
        public void SUNMD_GetVIPLiveOnSiteRollTranList_LabelTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPLiveOnSiteRollTranList_Label")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPLiveOnSiteRollTranList_Label").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPLiveOnSiteRollTranList_Label(rt.pCompNo, rt.pUsrID, rt.pRollTranNo);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult), __testresultlist);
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
        public void SUNMD_GetVIPLiveStaffMonitorListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPLiveStaffMonitorList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPLiveStaffMonitorList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPLiveStaffMonitorListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPLiveStaffMonitorList(rt.pUsrRid);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPLiveStaffMonitorListResult), __testresultlist);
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
        public void SUNMD_GetVIPRollTranInTouchListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPRollTranInTouchList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPRollTranInTouchList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPRollTranInTouchListResult> _rtnList = null;

                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPRollTranInTouchList(rt.pRollTranNo);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPRollTranInTouchListResult), __testresultlist);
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
        public void SUNMD_GetVIPRollTranInTouchList_IdentityTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPRollTranInTouchList_Identity")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPRollTranInTouchList_Identity").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPRollTranInTouchList_IdentityResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPRollTranInTouchList_Identity(rt.pRollTranNo);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPRollTranInTouchList_IdentityResult), __testresultlist);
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
        public void SUNMD_GetVIPRollTranInTouchList_StaffTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPRollTranInTouchList_Staff")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPRollTranInTouchList_Staff").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPRollTranInTouchList_StaffResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPRollTranInTouchList_Staff(rt.pRollTranNo);

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPRollTranInTouchList_StaffResult), __testresultlist);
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
        public void SUNMD_GetVIPTouchOptionTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNMD_GetVIPTouchOption")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNMD_GetVIPTouchOption").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.InputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNMD_GetVIPTouchOptionResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNMD_GetVIPTouchOption();

                        if (_rtnList != null) {
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNMD_GetVIPTouchOptionResult), __testresultlist);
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
        public void GetRequestOrderListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRequestOrderList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRequestOrderList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetRequestOrderListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) // when wType = [STRUCTURE] skip this
                            _rtnList = __info.GetRequestOrderList(JsonConvert.DeserializeObject<GetRequestOrderListRt>(_t.InputJson));

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRequestOrderListRp), __testresultlist);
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
        public void GetRequestOrderOptionListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRequestOrderOptionList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRequestOrderOptionList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetRequestOrderOptionListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) // when wType = [STRUCTURE] skip this
                            _rtnList = __info.GetRequestOrderOptionList(JsonConvert.DeserializeObject<GetRequestOrderOptionListRt>(_t.InputJson));

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRequestOrderOptionListRp), __testresultlist);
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
        public void ConvertTipsTranStatusToCharTest() {
            if (__testCaseList.Any(x => x.FunctionName == "ConvertTipsTranStatusToChar")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ConvertTipsTranStatusToChar").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<TestReturnModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) { // when wType = [STRUCTURE] skip this
                            TestRequestModel _rt = JsonConvert.DeserializeObject<TestRequestModel>(_t.InputJson);
                            char? _rtn;
                            _rtn = __info.ConvertTipsTranStatusToChar(_rt.pStatus);
                            _rtnList = new List<TestReturnModel>();
                            _rtnList.Add(new TestReturnModel() { wType = "Result", wStatus = _rtn.ToString() });
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRequestOrderOptionListRp), __testresultlist);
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
        public void InTouchStatusConverterTest() {
            if (__testCaseList.Any(x => x.FunctionName == "InTouchStatusConverter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "InTouchStatusConverter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<TestReturnModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) { // when wType = [STRUCTURE] skip this
                            TestRequestModel _rt = JsonConvert.DeserializeObject<TestRequestModel>(_t.InputJson);
                            char _rtn;
                            _rtn = __info.InTouchStatusConverter(_rt.pStatus);
                            _rtnList = new List<TestReturnModel>();
                            _rtnList.Add(new TestReturnModel() { wType = "Result", wStatus = _rtn.ToString() });
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRequestOrderOptionListRp), __testresultlist);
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
        public void ServiceStatusConverterTest() {
            if (__testCaseList.Any(x => x.FunctionName == "ServiceStatusConverter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ServiceStatusConverter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<TestReturnModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) { // when wType = [STRUCTURE] skip this
                            TestRequestModel _rt = JsonConvert.DeserializeObject<TestRequestModel>(_t.InputJson);
                            char _rtn;
                            _rtn = __info.ServiceStatusConverter(_rt.pStatus);
                            _rtnList = new List<TestReturnModel>();
                            _rtnList.Add(new TestReturnModel() { wType = "Result", wStatus = _rtn.ToString() });
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRequestOrderOptionListRp), __testresultlist);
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

        //    [Test()]
        //    public void GetVIPRollTranInTouchListModel_InTouchAgentIdentityLstTest {
        //        private method
        //    }

        //    [Test()]
        //    public void GetVIPRollTranInTouchListModel_InTouchAgentIdentityLst {
        //        private method
        //    }

        //    [Test()]
        //    public void GetVIPRollTranInTouchListModel_TouchLstTest {
        //        private method
        //    }

        [Test()]
        public void SetTipsTranTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetTipsTran")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetTipsTran").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SetTipsTranRecordRp> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetTipsTran(JsonConvert.DeserializeObject<SetTipsTranRecordRt>(_t.InputJson));
                                if (_rtnList != null) {
                                    if (_rtnList.Content.wCode == 0) {
                                        _t.RtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else if (_rtnList.Content.wMessage != null) {
                                        _t.RtnMsg = _rtnList.Content.wMessage;
                                        _rtnMsg = _rtnList.Content.wMessage;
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
        public void SetTipsTran_AfterDepositTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetTipsTran_AfterDeposit")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetTipsTran_AfterDeposit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SetTipsTran_AfterDepositRp> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetTipsTran_AfterDeposit(JsonConvert.DeserializeObject<SetTipsTran_AfterDepositRt>(_t.InputJson));
                                if (_rtnList != null) {
                                    if (_rtnList.Content.wCode == 0) {
                                        _t.RtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else if (_rtnList.Content.wMessage != null) {
                                        _t.RtnMsg = _rtnList.Content.wMessage;
                                        _rtnMsg = _rtnList.Content.wMessage;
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
        public void SetRequestOrderTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SetRequestOrder")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetRequestOrder").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SetRequestOrderRp> _rtnList = null;

                    try {
                        if (Func.IsSetUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetRequestOrder(JsonConvert.DeserializeObject<SetRequestOrderRt>(_t.InputJson));
                                _t.RtnErrCode = _rtnErrCode;
                                _t.RtnMsg = _rtnMsg;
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
        public void GetAgentRollingRoomCntSMSTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentRollingRoomCntSMS")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentRollingRoomCntSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string msg = ". Msg => ";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetAgentRollingRoomCntSMSRp> _rtnList = null;

                    msg += "J: " + _t.InputJson + "; ";

                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.GetAgentRollingRoomCntSMS(JsonConvert.DeserializeObject<GetAgentRollingRoomCntSMSRt>(_t.InputJson));
                                msg += "Called; ";
                                _t.RtnErrCode = _rtnErrCode;
                                _t.RtnMsg = _rtnMsg;
                            }
                        } else {
                            msg += "F@T; ";
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentRollingRoomCntSMSRp), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            msg += "F@A; ";
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        msg += "F@B; ";
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg + msg);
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
        public void GetDeptRoomPriceTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetDeptRoomPrice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetDeptRoomPrice").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string msg = ". Msg => ";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetDeptRoomPriceRp> _rtnList = null;

                    msg += "J: " + _t.InputJson + "; ";

                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.GetDeptRoomPrice(JsonConvert.DeserializeObject<GetDeptRoomPriceRt>(_t.InputJson));
                                msg += "Called; ";
                                _t.RtnErrCode = _rtnErrCode;
                                _t.RtnMsg = _rtnMsg;
                            }
                        } else {
                            msg += "F@T; ";
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomPriceRp), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            msg += "F@A; ";
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        msg += "F@B; ";
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg + msg);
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
        public void GetDeptRoomSummaryReportTest() {
            /* Method call CRM report (SUNCRM_GetRptDeptRoomSummary) and this test at CRM UT
            if (__testCaseList.Any(x => x.FunctionName == "GetDeptRoomSummaryReport")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetDeptRoomSummaryReport").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string msg = ". Msg => ";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetDeptRoomSummaryReportRp> _rtnList = null;

                    msg += "J: " + _t.InputJson + "; ";

                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.GetDeptRoomSummaryReport(JsonConvert.DeserializeObject<GetDeptRoomSummaryReportRt>(_t.InputJson));
                                msg += "Called; ";
                                _t.RtnErrCode = _rtnErrCode;
                                _t.RtnMsg = _rtnMsg;
                            }
                        } else {
                            msg += "F@T; ";
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            msg += "F@A; ";
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        msg += "F@B; ";
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg + msg);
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
        public void GetDeptRoomRequestChatImageTest() {

            /* SP Not Found
             *if (__testCaseList.Any(x => x.FunctionName == "GetDeptRoomRequestChatImage")) {
                 List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetDeptRoomRequestChatImage").ToList();
                 DateTime dtStart = DateTime.Now;
                 int iTestCaseSeqNo = 1;
                 string TestResult = "";
                 string msg = ". Msg => ";
                 string rtnMsg = "";
                 foreach (TestCaseModel _t in _tcl) {
                     string _rtnMsg = "";
                     int? _rtnErrCode = null;
                     Stopwatch _sw = Stopwatch.StartNew();
                     object _rtnListfin = null;
                     JsonResult<GetDeptRoomRequestChatImageRp> _rtnList = null;

                     msg += "J: " + _t.InputJson + "; ";

                     try {
                         if (Func.IsUnitTestCase(_t.Type)) {
                             using (TransactionScope scope = new TransactionScope()) {
                                 _rtnList = __info.GetDeptRoomRequestChatImage(JsonConvert.DeserializeObject<GetDeptRoomRequestChatImageRt>(_t.InputJson));
                                 msg += "Called; ";
                                 _t.RtnErrCode = _rtnErrCode;
                                 _t.RtnMsg = _rtnMsg;
                             }
                         } else {
                             msg += "F@T; ";
                         }
                         TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                         //__testresultlist.Add(_testResultDtlModel);
                         if (_testResultDtlModel.wTestResult == "Fail") {
                             msg += "F@A; ";
                             TestResult = "Fail";
                             rtnMsg = _testResultDtlModel.wTestResultMessage;
                         }
                     } catch (Exception _ex) {
                         TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                         //__testresultlist.Add(_testResultDtlModel);
                         msg += "F@B; ";
                         TestResult = "Fail";
                         rtnMsg = _testResultDtlModel.wTestResultMessage;
                     }
                     iTestCaseSeqNo++;
                 }
                 if (TestResult == "Fail") {
                     Assert.Fail(rtnMsg + msg);
                 } else {
                     Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                 }
             } else {
                 Stopwatch _sw = Stopwatch.StartNew();
                 string msg = "No insert record into qa.mUnitTest table for testing.";
                 __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                 Assert.Fail(msg);
             }*/
        }

        [Test()]
        public void SendSunPeopleIMMessageTest() {
            // no need to test
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}