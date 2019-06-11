using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.WebAPI.CRMDB.Controllers.V1;
using RollsMary.WebAPI.CRMDB.DataContext;
using RollsMary.WebAPI.CRMDB.Models;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Diagnostics;
using System.Transactions;
using System.Web.Http.Results;
using System.Reflection;

namespace RollsMary.WebAPI.CRMDB.Info.Tests {
    [TestFixture()]
    public class CRMDBv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiCRMDBController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_CRMDB");
                }

                if (__info == null)
                    __info = new ApiCRMDBController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetAgentCheckInByCageTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCheckInByCage"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckInByCage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentCheckInByCageLst _result = null;
                    List<CRMDB_GetAgentCheckInByCageLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCheckInByCage(JsonConvert.DeserializeObject<CRMDB_GetAgentCheckInByCageRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentCheckInByCageLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentCheckInByCageLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentCheckInByCageLst), __testresultlist);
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
        public void GetAgentFollowTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentFollow"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentFollowLst _result = null;
                    List<CRMDB_GetAgentFollowLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentFollow(JsonConvert.DeserializeObject<CRMDB_GetAgentFollowRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentFollowLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentFollowLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentFollowLst), __testresultlist);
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
        public void GetAgentHSCheckInTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentHSCheckIn"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSCheckIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentHSCheckInLst _result = null;
                    List<CRMDB_GetAgentHSCheckInLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentHSCheckIn(JsonConvert.DeserializeObject<CRMDB_GetAgentHSCheckInRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentHSCheckInLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentHSCheckInLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentHSCheckInLst), __testresultlist);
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
        public void GetAgentHSCreditTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentHSCredit"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSCredit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentHSCreditLst _result = null;
                    List<CRMDB_GetAgentHSCreditLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentHSCredit(JsonConvert.DeserializeObject<CRMDB_GetAgentHSCreditRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentHSCreditLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentHSCreditLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentHSCreditLst), __testresultlist);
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
        public void GetAgentHSExpenseTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentHSExpense"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentHSExpenseLst _result = null;
                    List<CRMDB_GetAgentHSExpenseLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentHSExpense(JsonConvert.DeserializeObject<CRMDB_GetAgentHSExpenseRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentHSExpenseLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentHSExpenseLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentHSExpenseLst), __testresultlist);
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
        public void GetAgentHSRollingTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentHSRolling"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSRolling").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentHSRollingLst _result = null;
                    List<CRMDB_GetAgentHSRollingLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentHSRolling(JsonConvert.DeserializeObject<CRMDB_GetAgentHSRollingRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentHSRollingLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentHSRollingLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentHSRollingLst), __testresultlist);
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
        public void GetAgentHSWinLossTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentHSWinLoss"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSWinLoss").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentHSWinLoss _result = null;
                    List<CRMDB_GetAgentHSWinLoss> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentHSWinLoss(JsonConvert.DeserializeObject<CRMDB_GetAgentHSWinLossRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentHSWinLoss>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentHSWinLoss();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentHSWinLoss), __testresultlist);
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
        public void GetAgentInfoTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInfo"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentInfo _result = null;
                    List<CRMDB_GetAgentInfo> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInfo(JsonConvert.DeserializeObject<CRMDB_GetAgentInfoRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentInfo>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentInfo();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentInfo), __testresultlist);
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
        public void GetAgentInHouseSummaryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInHouseSummary"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryPlaceLst _result = null;
                    List<AgentSummaryPlaceLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInHouseSummary(JsonConvert.DeserializeObject<CRMDB_GetAgentInHouseSummaryRt>(_t.wInputJson));
                        _rtnList = new List<AgentSummaryPlaceLst>();
                        if (_result == null)
                        {
                            _result = new AgentSummaryPlaceLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryPlaceLst), __testresultlist);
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
        public void GetAgentLastTranTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLastTran"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLastTran").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentLastTran _result = null;
                    List<CRMDB_GetAgentLastTran> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentLastTran(JsonConvert.DeserializeObject<CRMDB_GetAgentLastTranRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentLastTran>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentLastTran();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentLastTran), __testresultlist);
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
        public void GetAgentRelatedAccountTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentRelatedAccount"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelatedAccount").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentRelatedAccountLst _result = null;
                    List<CRMDB_GetAgentRelatedAccountLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentRelatedAccount(JsonConvert.DeserializeObject<CRMDB_GetAgentRelatedAccountRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentRelatedAccountLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentRelatedAccountLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentRelatedAccountLst), __testresultlist);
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
        public void GetAgentTreeViewTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentTreeView"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTreeView").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CRMDB_GetAgentTreeViewLst _result = null;
                    List<CRMDB_GetAgentTreeViewLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentTreeView(JsonConvert.DeserializeObject<CRMDB_GetAgentTreeViewRt>(_t.wInputJson));
                        _rtnList = new List<CRMDB_GetAgentTreeViewLst>();
                        if (_result == null)
                        {
                            _result = new CRMDB_GetAgentTreeViewLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CRMDB_GetAgentTreeViewLst), __testresultlist);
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

        //[Test()]
        //public void GetCiscoActionHistoryTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "GetCiscoActionHistory")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCiscoActionHistory").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string errMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetCiscoActionHistoryResult> _rtnList = null;
        //            try {
        //                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
        //                    _rtnList = __info.GetCiscoActionHistory(JsonConvert.DeserializeObject<GetCiscoActionHistoryModel>(_t.wInputJson)).Content.data_list;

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
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}

        /*

        [Test()]
        public void GetAgentInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentInfo _rtnList = __info.GetAgentInfo(JsonConvert.DeserializeObject<CRMDB_GetAgentInfoRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        //2018
        [Test()]
        public void GetAgentRelatedAccountTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelatedAccount").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentRelatedAccountLst _rtnList = __info.GetAgentRelatedAccount(JsonConvert.DeserializeObject<CRMDB_GetAgentRelatedAccountRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentTreeViewTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTreeView").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentTreeViewLst _rtnList = __info.GetAgentTreeView(JsonConvert.DeserializeObject<CRMDB_GetAgentTreeViewRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSCheckInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSCheckIn").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSCheckInLst _rtnList = __info.GetAgentHSCheckIn(JsonConvert.DeserializeObject<CRMDB_GetAgentHSCheckInRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSRolling").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSRollingLst _rtnList = __info.GetAgentHSRolling(JsonConvert.DeserializeObject<CRMDB_GetAgentHSRollingRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSExpense").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSExpenseLst _rtnList = __info.GetAgentHSExpense(JsonConvert.DeserializeObject<CRMDB_GetAgentHSExpenseRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSWinLossTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSWinLoss").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSWinLoss _rtnList = __info.GetAgentHSWinLoss(JsonConvert.DeserializeObject<CRMDB_GetAgentHSWinLossRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSCreditTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSCredit").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSCreditLst _rtnList = __info.GetAgentHSCredit(JsonConvert.DeserializeObject<CRMDB_GetAgentHSCreditRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentInHouseSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryPlaceLst _rtnList = __info.GetAgentInHouseSummary(JsonConvert.DeserializeObject<CRMDB_GetAgentInHouseSummaryRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentLastTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLastTran").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentLastTran _rtnList = __info.GetAgentLastTran(JsonConvert.DeserializeObject<CRMDB_GetAgentLastTranRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentCheckInByCageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckInByCage").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentCheckInByCageLst _rtnList = __info.GetAgentCheckInByCage(JsonConvert.DeserializeObject<CRMDB_GetAgentCheckInByCageRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentFollowTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollow").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentFollowLst _rtnList = __info.GetAgentFollow(JsonConvert.DeserializeObject<CRMDB_GetAgentFollowRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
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