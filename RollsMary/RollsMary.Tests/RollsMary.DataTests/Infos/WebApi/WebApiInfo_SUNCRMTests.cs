using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.CRMWebApiContext;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;


namespace RollsMary.Data.Infos.WebApi.Tests {
    [TestFixture()]
    public partial class WebApiInfoTests {

        [Test()]
        public void SUNCRM_GetUsrTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetUsr")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetUsr").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetUsrResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this
                            _rtnList = __info.SUNCRM_GetUsr(JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson).wActionCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetUsrResult), __testresultlist);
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
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentActivityDateTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentActivityDate"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentActivityDate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentActivityDateResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentActivityDate(rt.pAgentCodeIn, rt.pDate.GetValueOrDefault(), ref _rtnErrCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentActivityDateResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCheckInTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCheckIn"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCheckInResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCheckIn(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCheckInResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCheckIn_tagsTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCheckIn_tags"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckIn_tags").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCheckIn_tagsResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCheckIn_tags(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCheckIn_tagsResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCheckinActivitiesTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCheckinActivities"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckinActivities").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCheckinActivitiesResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCheckinActivities(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCheckinActivitiesResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCheckinActivitiesDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCheckinActivitiesDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckinActivitiesDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCheckinActivitiesDtl(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCheckinActivitiesDtlResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCodeInTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCodeIn"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCodeIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCodeInResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCodeIn(rt.pAgentCodeIn, rt.pUsrId, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCodeInResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCommentTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentComment"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentComment").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCommentResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentComment(rt.pAgentCodeIn, rt.pType, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCommentResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCreditTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCredit"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCredit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCreditResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCredit(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCreditResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCredit_tagsTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCredit_tags"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCredit_tags").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCredit_tagsResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCredit_tags(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCredit_tagsResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCreditHistoryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCreditHistory"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditHistory").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCreditHistoryResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCreditHistory(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCreditHistoryResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCreditHistoryPresetTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCreditHistoryPreset"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditHistoryPreset").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCreditHistoryPresetResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCreditHistoryPreset(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCreditHistoryPresetResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCreditV2Test()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCreditV2"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUNCRM_GetAgentCreditV2Result _result = null;
                    List<SUNCRM_GetAgentCreditV2Result> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.SUNCRM_GetAgentCreditV2(rt.pAgentCodeIn, ref _rtnMsg);
                        _rtnList = new List<SUNCRM_GetAgentCreditV2Result>();
                        if (_result == null)
                        {
                            _result = new SUNCRM_GetAgentCreditV2Result();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCreditV2Result), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentCreditV2MthDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentCreditV2MthDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditV2MthDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentCreditV2MthDtlResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentCreditV2MthDtl(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentCreditV2MthDtlResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentExpensesTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentExpenses"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentExpenses").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentExpensesResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentExpenses(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentExpensesResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentFavoriteVIPHotelTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentFavoriteVIPHotel"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentFavoriteVIPHotel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentFavoriteVIPHotelResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentFavoriteVIPHotel(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentFavoriteVIPHotelResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentFollowTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentFollow"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentFollowResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentFollow(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentFollowResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentGamingProductsTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentGamingProducts"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentGamingProducts").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentGamingProductsResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentGamingProducts(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentGamingProductsResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentImageTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentImage"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentImage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentImageResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentImage(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentImageResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentLastActivityTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentLastActivity"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentLastActivity").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentLastActivityResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentLastActivity(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentLastActivityResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMSTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentListForSMS"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentListForSMSResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentListForSMS(rt.pAgentCodeIn, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentListForSMSResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMS_CreditTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentListForSMS_Credit"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS_Credit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentListForSMS_CreditResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentListForSMS_Credit(rt.pAgentCodeIn, rt.pSearchKeyword, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentListForSMS_CreditResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMS_FollowTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentListForSMS_Follow"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS_Follow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentListForSMS_FollowResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentListForSMS_Follow(rt.pAgentCodeIn, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentListForSMS_FollowResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMS_LabelTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentListForSMS_Label"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS_Label").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentListForSMS_LabelResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentListForSMS_Label(rt.pAgentCodeIn, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentListForSMS_LabelResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentMeetUpDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentMeetUpDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUpDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentMeetUpDtlResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentMeetUpDtl(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentMeetUpDtlResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentMeetUpTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentMeetUp"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUp").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentMeetUpResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentMeetUp(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentMeetUpResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

                [Test()]
        public void SUNCRM_GetAgentMeetUpV2Test()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentMeetUpV2"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUpV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentMeetUpV2Result> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentMeetUpV2(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentMeetUpV2Result), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentPerformanceTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPerformance"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPerformance").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPerformanceResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPerformance(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPerformanceResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentPerformance_RollingTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPerformance_Rolling"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPerformance_Rolling").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPerformance_RollingResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPerformance_Rolling(rt.pAgentCodeIn, rt.pAgentTypeAP, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPerformance_RollingResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentPerformanceV2Test()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPerformanceV2"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPerformanceV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPerformanceV2Result> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPerformanceV2(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPerformanceV2Result), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentPreferenceAndInterestTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterest"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPreferenceAndInterestResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterest(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPreferenceAndInterestResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentPreferenceAndInterestV2_DetailsTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Details"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Details").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterestV2_Details(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentPreferenceAndInterestV2_MasterTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Master"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Master").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterestV2_Master(ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentProfileTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentProfile"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentProfile").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentProfileResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentProfile(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentProfileResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentRollingDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentRollingDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentRollingDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentRollingDtlResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentRollingDtl(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentRollingDtlResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentSavingHistoryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentSavingHistory"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentSavingHistory").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentSavingHistoryResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentSavingHistory(rt.pAgentCodeIn, rt.pTop, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentSavingHistoryResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentSavingHistoryV2Test()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentSavingHistoryV2"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentSavingHistoryV2").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    int pPageIndex = 0;
                    int? pTotalPageNum = 0;
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentSavingHistoryV2Result> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentSavingHistoryV2(rt.pAgentCodeIn, rt.pCutOffDate, pPageIndex, rt.pPageSize, ref pTotalPageNum, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentSavingHistoryV2Result), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentScheduleTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentSchedule"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentSchedule").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentScheduleResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentSchedule(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentScheduleResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentScheduleByDateTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentScheduleByDate"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentScheduleByDate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentScheduleByDateResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentScheduleByDate(rt.pAgentCodeIn, rt.pFmDate.GetValueOrDefault(), rt.pToDate.GetValueOrDefault(), ref _rtnErrCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentScheduleByDateResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentShoppingRecordTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentShoppingRecord"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentShoppingRecord").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentShoppingRecordResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentShoppingRecord(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentShoppingRecordResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentTreeViewTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentTreeView"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentTreeView").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentTreeViewResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentTreeView(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentTreeViewResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentType_tagsTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentType_tags"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentType_tags").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentType_tagsResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentType_tags(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentType_tagsResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetAgentWinLossDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetAgentWinLossDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentWinLossDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetAgentWinLossDtlResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetAgentWinLossDtl(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetAgentWinLossDtlResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetCRMContactTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetCRMContact"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetCRMContact").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetCRMContactResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.SUNCRM_GetCRMContact(rt.pAgentCodeIn, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetCRMContactResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SUNCRM_GetIsAgentFollowTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetIsAgentFollow"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetIsAgentFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUNCRM_GetIsAgentFollowResult _result = null;
                    List<SUNCRM_GetIsAgentFollowResult> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.SUNCRM_GetIsAgentFollow(rt.pADAccount, rt.pAgentCodeIn, ref _rtnMsg);
                        _rtnList = new List<SUNCRM_GetIsAgentFollowResult>();
                        if (_result == null)
                        {
                            _result = new SUNCRM_GetIsAgentFollowResult();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetIsAgentFollowResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(errMsg);
                }
                else
                {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            }
            else
            {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }
    }
}