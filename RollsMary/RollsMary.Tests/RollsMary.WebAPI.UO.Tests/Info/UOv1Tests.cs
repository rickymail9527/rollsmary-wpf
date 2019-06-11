using NUnit.Framework;
using Newtonsoft.Json;
using WebAPITestModel = RollsMary.Data.RequestModels.WebApi.WebAPITestModel;
using RollsMary.WebAPI.UO.Controllers.V1;
using RollsMary.WebAPI.UO.Models;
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
        public void GetAgentActiveRankTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentActiveRank"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentActiveRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCheckInRankLst _result = null;
                    List<AgentCheckInRankLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentActiveRank(_t.wInputJson);
                        _rtnList = new List<AgentCheckInRankLst>();
                        if (_result == null)
                        {
                            _result = new AgentCheckInRankLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCheckInRankLst), __testresultlist);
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
        public void GetAgentBFExpenseSummaryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentBFExpenseSummary"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBFExpenseSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentBFSummaryExpLst _result = null;
                    List<AgentBFSummaryExpLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentBFExpenseSummary(_t.wInputJson);
                        _rtnList = new List<AgentBFSummaryExpLst>();
                        if (_result == null)
                        {
                            _result = new AgentBFSummaryExpLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentBFSummaryExpLst), __testresultlist);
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
        public void GetAgentBFPointSummaryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentBFPointSummary"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBFPointSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentBFSummaryPointLst _result = null;
                    List<AgentBFSummaryPointLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentBFPointSummary(_t.wInputJson);
                        _rtnList = new List<AgentBFSummaryPointLst>();
                        if (_result == null)
                        {
                            _result = new AgentBFSummaryPointLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentBFSummaryPointLst), __testresultlist);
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
        public void GetAgentCardBalTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCardBal"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCardBal").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCardBalLst _result = null;
                    List<AgentCardBalLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentCardBal(_t.wInputJson);
                        _rtnList = new List<AgentCardBalLst>();
                        if (_result == null)
                        {
                            _result = new AgentCardBalLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCardBalLst), __testresultlist);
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
        public void GetAgentExpenseDetailTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentExpenseDetail"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentExpenseDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentExpenseDetailLst _result = null;
                    List<AgentExpenseDetailLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentExpenseDetail(_t.wInputJson);
                        _rtnList = new List<AgentExpenseDetailLst>();
                        if (_result == null)
                        {
                            _result = new AgentExpenseDetailLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentExpenseDetailLst), __testresultlist);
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
        public void GetAgentIDCopyTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentIDCopy"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentIDCopy").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetAgentIDCopy(_t.wInputJson);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
                            _result = __info.GetAgentInHouseSummary(_t.wInputJson);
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
        public void GetAgentInHouseSummaryByCageTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInHouseSummaryByCage"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummaryByCage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryPlaceByCageLst _result = null;
                    List<AgentSummaryPlaceByCageLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInHouseSummaryByCage(_t.wInputJson);
                        _rtnList = new List<AgentSummaryPlaceByCageLst>();
                        if (_result == null)
                        {
                            _result = new AgentSummaryPlaceByCageLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryPlaceByCageLst), __testresultlist);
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
        public void GetAgentInterestCalcTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentInterestCalc"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInterestCalc").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInterest _result = null;
                    List<AgentInterest> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentInterestCalc(_t.wInputJson);
                        _rtnList = new List<AgentInterest>();
                        if (_result == null)
                        {
                            _result = new AgentInterest();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInterest), __testresultlist);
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
        public void GetAgentLevelInfoTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLevelInfo"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLevelInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentLevelInfoLst _result = null;
                    List<AgentLevelInfoLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentLevelInfo(_t.wInputJson);
                        _rtnList = new List<AgentLevelInfoLst>();
                        if (_result == null)
                        {
                            _result = new AgentLevelInfoLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentLevelInfoLst), __testresultlist);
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
        public void GetAgentMakerDetailByTypeTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMakerDetailByType"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMakerDetailByType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryIOUDtlLst _result = null;
                    List<AgentSummaryIOUDtlLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMakerDetailByType(_t.wInputJson);
                        _rtnList = new List<AgentSummaryIOUDtlLst>();
                        if (_result == null)
                        {
                            _result = new AgentSummaryIOUDtlLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryIOUDtlLst), __testresultlist);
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
        public void GetAgentMakerSummaryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMakerSummary"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMakerSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryIOULst _result = null;
                    List<AgentSummaryIOULst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMakerSummary(_t.wInputJson);
                        _rtnList = new List<AgentSummaryIOULst>();
                        if (_result == null)
                        {
                            _result = new AgentSummaryIOULst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryIOULst), __testresultlist);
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
        public void GetAgentMarkerRankTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentMarkerRank"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarkerRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentIOURankLst _result = null;
                    List<AgentIOURankLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentMarkerRank(_t.wInputJson);
                        _rtnList = new List<AgentIOURankLst>();
                        if (_result == null)
                        {
                            _result = new AgentIOURankLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentIOURankLst), __testresultlist);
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
        public void GetAgentPointTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPoint"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPoint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPointLst _result = null;
                    List<AgentPointLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPoint(_t.wInputJson, true);
                        _rtnList = new List<AgentPointLst>();
                        if (_result == null)
                        {
                            _result = new AgentPointLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPointLst), __testresultlist);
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
        public void GetAgentPointDtlByMthTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPointDtlByMth"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPointDtlByMth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPointDtlByMthLst _result = null;
                    List<AgentPointDtlByMthLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentPointDtlByMth(_t.wInputJson, true);
                        _rtnList = new List<AgentPointDtlByMthLst>();
                        if (_result == null)
                        {
                            _result = new AgentPointDtlByMthLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPointDtlByMthLst), __testresultlist);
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
        public void GetAgentRollingRankTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentRollingRank"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRollingRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentRollingRankLst _result = null;
                    List<AgentRollingRankLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentRollingRank(_t.wInputJson);
                        _rtnList = new List<AgentRollingRankLst>();
                        if (_result == null)
                        {
                            _result = new AgentRollingRankLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentRollingRankLst), __testresultlist);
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
        public void GetAgentSavingDetailTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSavingDetail"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSavingDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSavingDetailLst _result = null;
                    List<AgentSavingDetailLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSavingDetail(_t.wInputJson);
                        _rtnList = new List<AgentSavingDetailLst>();
                        if (_result == null)
                        {
                            _result = new AgentSavingDetailLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSavingDetailLst), __testresultlist);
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
        public void GetAgentSMSTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMS"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSLst _result = null;
                    List<AgentSMSLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMS(_t.wInputJson);
                        _rtnList = new List<AgentSMSLst>();
                        if (_result == null)
                        {
                            _result = new AgentSMSLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSMSLst), __testresultlist);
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
        public void GetAgentSMSByPhoneNoTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMSByPhoneNo"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSByPhoneNoLst _result = null;
                    List<AgentSMSByPhoneNoLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNo(_t.wInputJson);
                        _rtnList = new List<AgentSMSByPhoneNoLst>();
                        if (_result == null)
                        {
                            _result = new AgentSMSByPhoneNoLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSMSByPhoneNoLst), __testresultlist);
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
        public void GetAgentSMSByPhoneNoBySequenceTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMSByPhoneNoBySequence"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNoBySequence").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSByPhoneNoBySequenceLst _result = null;
                    List<AgentSMSByPhoneNoBySequenceLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNoBySequence(_t.wInputJson);
                        _rtnList = new List<AgentSMSByPhoneNoBySequenceLst>();
                        if (_result == null)
                        {
                            _result = new AgentSMSByPhoneNoBySequenceLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSMSByPhoneNoBySequenceLst), __testresultlist);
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
        public void GetAgentSummaryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSummary"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryLst _result = null;
                    List<AgentSummaryLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSummary(_t.wInputJson, true);
                        _rtnList = new List<AgentSummaryLst>();
                        if (_result == null)
                        {
                            _result = new AgentSummaryLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryLst), __testresultlist);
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
        public void GetAgentSummaryDetailTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSummaryDetail"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSummaryDtlLst _result = null;
                    List<AgentSummaryDtlLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSummaryDetail(_t.wInputJson);
                        _rtnList = new List<AgentSummaryDtlLst>();
                        if (_result == null)
                        {
                            _result = new AgentSummaryDtlLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentSummaryDtlLst), __testresultlist);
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
        public void GetAgentWinlossRankTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentWinlossRank"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentWinlossRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentWinlossRankLst _result = null;
                    List<AgentWinlossRankLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentWinlossRank(_t.wInputJson);
                        _rtnList = new List<AgentWinlossRankLst>();
                        if (_result == null)
                        {
                            _result = new AgentWinlossRankLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentWinlossRankLst), __testresultlist);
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
        public void GetCodeDictTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCodeDict"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCodeDict").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    LookUpLangLst _result = null;
                    List<LookUpLangLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCodeDict(_t.wInputJson);
                        _rtnList = new List<LookUpLangLst>();
                        if (_result == null)
                        {
                            _result = new LookUpLangLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(LookUpLangLst), __testresultlist);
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
        public void GetCompanyCommByAgentTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCompanyCommByAgent"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompanyCommByAgent").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CompCommDrinkDtlByAgentLst _result = null;
                    List<CompCommDrinkDtlByAgentLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetCompanyCommByAgent(_t.wInputJson);
                        _rtnList = new List<CompCommDrinkDtlByAgentLst>();
                        if (_result == null)
                        {
                            _result = new CompCommDrinkDtlByAgentLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CompCommDrinkDtlByAgentLst), __testresultlist);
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
        public void GetDailyForeignExchangeRateTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDailyForeignExchangeRate"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDailyForeignExchangeRate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CurrencyRateLst _result = null;
                    List<CurrencyRateLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetDailyForeignExchangeRate(_t.wInputJson);
                        _rtnList = new List<CurrencyRateLst>();
                        if (_result == null)
                        {
                            _result = new CurrencyRateLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CurrencyRateLst), __testresultlist);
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
        public void GetFreezeDepositDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetFreezeDepositDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezeDepositDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    FreezeDepositDtlLst _result = null;
                    List<FreezeDepositDtlLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezeDepositDtl(_t.wInputJson);
                        _rtnList = new List<FreezeDepositDtlLst>();
                        if (_result == null)
                        {
                            _result = new FreezeDepositDtlLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(FreezeDepositDtlLst), __testresultlist);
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
        public void GetFreezeMarkerDtlTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetFreezeMarkerDtl"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezeMarkerDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    FreezeMarkerDtlLst _result = null;
                    List<FreezeMarkerDtlLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezeMarkerDtl(_t.wInputJson);
                        _rtnList = new List<FreezeMarkerDtlLst>();
                        if (_result == null)
                        {
                            _result = new FreezeMarkerDtlLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(FreezeMarkerDtlLst), __testresultlist);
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
        public void GetFreezePenaltyDetailTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetFreezePenaltyDetail"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezePenaltyDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    FreezePenaltySummaryLst _result = null;
                    List<FreezePenaltySummaryLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetFreezePenaltyDetail(_t.wInputJson);
                        _rtnList = new List<FreezePenaltySummaryLst>();
                        if (_result == null)
                        {
                            _result = new FreezePenaltySummaryLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(FreezePenaltySummaryLst), __testresultlist);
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
        public void GetIOURecordHisTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetIOURecordHis"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOURecordHis").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    IOURecordHistLst _result = null;
                    List<IOURecordHistLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetIOURecordHis(_t.wInputJson);
                        _rtnList = new List<IOURecordHistLst>();
                        if (_result == null)
                        {
                            _result = new IOURecordHistLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(IOURecordHistLst), __testresultlist);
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
        public void GetPenaltyDetailTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPenaltyDetail"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPenaltyDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    PenaltySummaryLst _result = null;
                    List<PenaltySummaryLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetPenaltyDetail(_t.wInputJson);
                        _rtnList = new List<PenaltySummaryLst>();
                        if (_result == null)
                        {
                            _result = new PenaltySummaryLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(PenaltySummaryLst), __testresultlist);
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
        public void GetReportCommissionTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReportCommission"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportCommission").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    byte[] _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetReportCommission(_t.wInputJson);


                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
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
        //public void GetReportExpenseTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.Part1.cs - GetRptExpTranByFilter
        //}

        //[Test()]
        //public void GetReportMarkerTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.Part2.cs - GetMarkerReport
        //}

        //[Test()]
        //public void GetReportMarkerForeignTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.cs - GetSpecialMarkerReport
        //}

        //[Test()]
        //public void GetReportMarkerOperateTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.cs - GetSpecialMarkerReport
        //}

        //[Test()]
        //public void GetReportMarkerTranTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.cs - GetCageNameList_ByCageNoList
        //}

        //[Test()]
        //public void GetReportRollingDetailTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.Part2.cs - GetRptRollRatioEnq
        //}

        //[Test()]
        //public void GetReportRollingSummaryTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.Part2.cs - GetRollingSum
        //}

        //[Test()]
        //public void GetReportStoreTest()
        //{
        //    //Done in - RollsMary.Data.Report.ReportInfo.Part1.cs - GetRptChipTranDtl
        //}

        [Test()]
        public void GetShareRollingRankTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetShareRollingRank"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShareRollingRank").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    ShareRollingRankLst _result = null;
                    List<ShareRollingRankLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetShareRollingRank(_t.wInputJson);
                        _rtnList = new List<ShareRollingRankLst>();
                        if (_result == null)
                        {
                            _result = new ShareRollingRankLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(ShareRollingRankLst), __testresultlist);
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
        public void GetSMSNotifySettingTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSNotifySetting"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSNotifySetting").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SMSNotifySettingLst _result = null;
                    List<SMSNotifySettingLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSMSNotifySetting(_t.wInputJson);
                        _rtnList = new List<SMSNotifySettingLst>();
                        if (_result == null)
                        {
                            _result = new SMSNotifySettingLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SMSNotifySettingLst), __testresultlist);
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
        public void GetSubAgentByCreateDateTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentByCreateDate"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentByCreateDate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInfoLst _result = null;
                    List<AgentInfoLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentByCreateDate(_t.wInputJson);
                        _rtnList = new List<AgentInfoLst>();
                        if (_result == null)
                        {
                            _result = new AgentInfoLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoLst), __testresultlist);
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
        public void GetSubAgentCreditTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentCredit"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentCredit").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentCreditLst _result = null;
                    List<AgentCreditLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentCredit(_t.wInputJson);
                        _rtnList = new List<AgentCreditLst>();
                        if (_result == null)
                        {
                            _result = new AgentCreditLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentCreditLst), __testresultlist);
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
        public void GetSubAgentInfoTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentInfo"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInfoDtl _result = null;
                    List<AgentInfoDtl> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentInfo(_t.wInputJson);
                        _rtnList = new List<AgentInfoDtl>();
                        if (_result == null)
                        {
                            _result = new AgentInfoDtl();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoDtl), __testresultlist);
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
        public void GetSubAgentInfoSummaryTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentInfoSummary"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentInfoSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SubAgentInfoSummaryLst _result = null;
                    List<SubAgentInfoSummaryLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentInfoSummary(_t.wInputJson);
                        _rtnList = new List<SubAgentInfoSummaryLst>();
                        if (_result == null)
                        {
                            _result = new SubAgentInfoSummaryLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SubAgentInfoSummaryLst), __testresultlist);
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
        public void GetSubAgentLatestTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentLatest"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentLatest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentInfoByTypeLst _result = null;
                    List<AgentInfoByTypeLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentLatest(_t.wInputJson);
                        _rtnList = new List<AgentInfoByTypeLst>();
                        if (_result == null)
                        {
                            _result = new AgentInfoByTypeLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoByTypeLst), __testresultlist);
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
        public void GetSubAgentMarkerTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentMarker"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentMarker").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentMarkerLst _result = null;
                    List<AgentMarkerLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentMarker(_t.wInputJson);
                        _rtnList = new List<AgentMarkerLst>();
                        if (_result == null)
                        {
                            _result = new AgentMarkerLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentMarkerLst), __testresultlist);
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
        public void GetSubAgentPenaltyLstTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentPenaltyLst"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentPenaltyLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentPenaltyLst _result = null;
                    List<AgentPenaltyLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentPenaltyLst(_t.wInputJson);
                        _rtnList = new List<AgentPenaltyLst>();
                        if (_result == null)
                        {
                            _result = new AgentPenaltyLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentPenaltyLst), __testresultlist);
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
        public void GetSubAgentRollingTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentRolling"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentRolling").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentRollingLst _result = null;
                    List<AgentRollingLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentRolling(_t.wInputJson);
                        _rtnList = new List<AgentRollingLst>();
                        if (_result == null)
                        {
                            _result = new AgentRollingLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentRollingLst), __testresultlist);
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
        public void GetSubAgentRollingByMonthsTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSubAgentRollingByMonths"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentRollingByMonths").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentRollingByMonthLst _result = null;
                    List<AgentRollingByMonthLst> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetSubAgentRollingByMonths(_t.wInputJson);
                        _rtnList = new List<AgentRollingByMonthLst>();
                        if (_result == null)
                        {
                            _result = new AgentRollingByMonthLst();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentRollingByMonthLst), __testresultlist);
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
        public void GetAgentSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryLst _rtnList = __info.GetAgentSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentSummaryDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryDetail").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryDtlLst _rtnList = __info.GetAgentSummaryDetail(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentCardBalTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCardBal").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentCardBalLst _rtnList = __info.GetAgentCardBal(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentSavingDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSavingDetail").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSavingDetailLst _rtnList = __info.GetAgentSavingDetail(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentExpenseDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentExpenseDetail").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentExpenseDetailLst _rtnList = __info.GetAgentExpenseDetail(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentPointDtlByMthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPointDtlByMth").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentPointDtlByMthLst _rtnList = __info.GetAgentPointDtlByMth(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentBFPointSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBFPointSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentBFSummaryPointLst _rtnList = __info.GetAgentBFPointSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentBFExpenseSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBFExpenseSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentBFSummaryExpLst _rtnList = __info.GetAgentBFExpenseSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentPointTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPoint").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentPointLst _rtnList = __info.GetAgentPoint(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetFreezeDepositDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezeDepositDtl").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                FreezeDepositDtlLst _rtnList = __info.GetFreezeDepositDtl(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetShareRollingRankTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShareRollingRank").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                ShareRollingRankLst _rtnList = __info.GetShareRollingRank(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentRollingRankTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRollingRank").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentRollingRankLst _rtnList = __info.GetAgentRollingRank(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentActiveRankTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentActiveRank").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentCheckInRankLst _rtnList = __info.GetAgentActiveRank(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentWinlossRankTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentWinlossRank").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentWinlossRankLst _rtnList = __info.GetAgentWinlossRank(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentMarkerRankTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMarkerRank").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentIOURankLst _rtnList = __info.GetAgentMarkerRank(_t.wInputJson);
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
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryPlaceLst _rtnList = __info.GetAgentInHouseSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentInHouseSummaryByCageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummaryByCage").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryPlaceByCageLst _rtnList = __info.GetAgentInHouseSummaryByCage(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentMakerSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMakerSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryIOULst _rtnList = __info.GetAgentMakerSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentMakerDetailByTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMakerDetailByType").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryIOUDtlLst _rtnList = __info.GetAgentMakerDetailByType(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentInterestCalcTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInterestCalc").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentInterest _rtnList = __info.GetAgentInterestCalc(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetPenaltyDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPenaltyDetail").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                PenaltySummaryLst _rtnList = __info.GetPenaltyDetail(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetFreezeMarkerDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezeMarkerDtl").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                FreezeMarkerDtlLst _rtnList = __info.GetFreezeMarkerDtl(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetFreezePenaltyDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFreezePenaltyDetail").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                FreezePenaltySummaryLst _rtnList = __info.GetFreezePenaltyDetail(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetDailyForeignExchangeRateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDailyForeignExchangeRate").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CurrencyRateLst _rtnList = __info.GetDailyForeignExchangeRate(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportMarkerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarker").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportMarker(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportMarkerTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarkerTran").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportMarkerTran(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportStoreTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportStore").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportStore(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportRollingSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportRollingSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportRollingSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportRollingDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportRollingDetail").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportRollingDetail(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportExpense").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportExpense(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportCommissionTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportCommission").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportCommission(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportMarkerForeignTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarkerForeign").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportMarkerForeign(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetReportMarkerOperateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportMarkerOperate").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetReportMarkerOperate(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSMSNotifySettingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSNotifySetting").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SMSNotifySettingLst _rtnList = __info.GetSMSNotifySetting(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentSMSTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMS").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSMSLst _rtnList = __info.GetAgentSMS(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentSMSByPhoneNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSMSByPhoneNoLst _rtnList = __info.GetAgentSMSByPhoneNo(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentSMSByPhoneNoBySequenceTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNoBySequence").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSMSByPhoneNoBySequenceLst _rtnList = __info.GetAgentSMSByPhoneNoBySequence(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentByCreateDateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentByCreateDate").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentInfoLst _rtnList = __info.GetSubAgentByCreateDate(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentLatestTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentLatest").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentInfoByTypeLst _rtnList = __info.GetSubAgentLatest(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentInfoSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentInfoSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SubAgentInfoSummaryLst _rtnList = __info.GetSubAgentInfoSummary(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentInfoDtl _rtnList = __info.GetSubAgentInfo(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentLevelInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLevelInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentLevelInfoLst _rtnList = __info.GetAgentLevelInfo(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentIDCopyTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentIDCopy").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                byte[] _rtnList = __info.GetAgentIDCopy(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentCreditTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentCredit").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentCreditLst _rtnList = __info.GetSubAgentCredit(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentRollingByMonthsTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentRollingByMonths").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentRollingByMonthLst _rtnList = __info.GetSubAgentRollingByMonths(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentPenaltyLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentPenaltyLst").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentPenaltyLst _rtnList = __info.GetSubAgentPenaltyLst(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetIOURecordHisTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOURecordHis").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                IOURecordHistLst _rtnList = __info.GetIOURecordHis(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentMarkerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentMarker").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentMarkerLst _rtnList = __info.GetSubAgentMarker(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetSubAgentRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSubAgentRolling").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                AgentRollingLst _rtnList = __info.GetSubAgentRolling(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCompanyCommByAgentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompanyCommByAgent").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CompCommDrinkDtlByAgentLst _rtnList = __info.GetCompanyCommByAgent(_t.wInputJson);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCodeDictTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCodeDict").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LookUpLangLst _rtnList = __info.GetCodeDict(_t.wInputJson);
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