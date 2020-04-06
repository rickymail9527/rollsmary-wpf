using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUNMDKPI.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class SUNMDKPIv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSUNMDKPIController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_MDKPI");
                }

                if (__info == null)
                    __info = new ApiSUNMDKPIController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetAgentInLostSunTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInLostSun")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInLostSun").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetAgentInLostRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentInLostSun(JsonConvert.DeserializeObject<KPIRequestContent>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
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
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentInLostRp), __testresultlist);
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
        public void GetAgentInLostSunV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInLostSunV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInLostSunV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetAgentInLostRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentInLostSunV2(JsonConvert.DeserializeObject<KPIRequestContent>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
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
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentInLostRp), __testresultlist);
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
        public void GetAgentMarkerTest() {
            //    -- GetTokenInfomation 
            //    if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMarker"))
            //    {
            //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarker").ToList();
            //        DateTime dtStart = DateTime.Now;
            //        int iTestCaseSeqNo = 1;
            //        string TestResult = "";
            //        string errMsg = "";
            //        foreach (TestCaseModel _t in _tcl)
            //        {
            //            string _rtnMsg = "";
            //            Stopwatch _sw = Stopwatch.StartNew();
            //            JsonResult<GetAgentMarkerRp> _rtnList = null;
            //            try
            //            {
            //                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
            //                    _rtnList = __info.GetAgentMarker(JsonConvert.DeserializeObject<GetAgentMarkerRt>(_t.wInputJson));

            //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentMarkerRp), __testresultlist);
            //                //__testresultlist.Add(_testResultDtlModel);
            //                if (_testResultDtlModel.wTestResult == "Fail")
            //                {
            //                    TestResult = "Fail";
            //                    errMsg = _testResultDtlModel.wTestResultMessage;
            //                }
            //            }
            //            catch (Exception _ex)
            //            {
            //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //                //__testresultlist.Add(_testResultDtlModel);
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //            iTestCaseSeqNo++;
            //        }
            //        if (TestResult == "Fail")
            //        {
            //            Assert.Fail(errMsg);
            //        }
            //        else
            //        {
            //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //        }
            //    }
            //    else
            //    {
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        string msg = "No insert record into qa.mUnitTest table for testing.";
            //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //        Assert.Fail(msg);
            //    }
        }

        [Test()]
        public void GetVersionTest() {
            //Get version
        }


        [Test()]
        public void GetMDTeamListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetMDTeamList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDTeamList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetMDTeamListRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetMDTeamList(JsonConvert.DeserializeObject<KPIRequestContent>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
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
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetMDTeamListRp), __testresultlist);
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
                    object _rtnList = null;
                    JsonResult<GetAgentSummaryDetailRp> _rtnLst = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnLst = __info.GetAgentSummaryDetail(JsonConvert.DeserializeObject<GetAgentSummaryDetailRt>(_t.wInputJson));

                        if (_rtnLst != null) {
                            if (_rtnLst.Content.wCode == 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _rtnLst.Content.wLst;
                            } else if (_rtnLst.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnLst.Content.wMessage;
                                _rtnMsg = _rtnLst.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentSummaryDetailRp), __testresultlist);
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
        public void GetAgentSummaryDetailV2Test() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSummaryDetailV2")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryDetailV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    JsonResult<GetAgentSummaryDetailRp> _rtnLst = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnLst = __info.GetAgentSummaryDetailV2(JsonConvert.DeserializeObject<GetAgentSummaryDetailRt>(_t.wInputJson));

                        if (_rtnLst != null) {
                            if (_rtnLst.Content.wCode == 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                _rtnList = _rtnLst.Content.wLst;
                            } else if (_rtnLst.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnLst.Content.wMessage;
                                _rtnMsg = _rtnLst.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentSummaryDetailRp), __testresultlist);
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
        public void GetHistoricalMarkerSumbyAgentnYearTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHistoricalMarkerSumbyAgentnYear")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHistoricalMarkerSumbyAgentnYear").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetHistoricalMarkerSumbyAgentnYearRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetHistoricalMarkerSumbyAgentnYear(JsonConvert.DeserializeObject<GetHistoricalMarkerSumbyAgentnYearRt>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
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
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHistoricalMarkerSumbyAgentnYearRp), __testresultlist);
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

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}