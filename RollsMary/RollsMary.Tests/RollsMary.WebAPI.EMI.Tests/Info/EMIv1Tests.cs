using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.WebAPI.EMI.Controllers.V1;
using RollsMary.WebAPI.EMI.DataContext;
using RollsMary.WebAPI.EMI.Models;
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

namespace RollsMary.WebAPI.EMI.Info.Tests {
    [TestFixture()]
    public class EMIv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiEMIController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_EMI");
                }

                if (__info == null)
                    __info = new ApiEMIController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetAvailableBalByCardNoTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAvailableBalByCardNo"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAvailableBalByCardNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    EMI_GetAvailabelBal _result = null;
                    List<EMI_GetAvailabelBal> _rtnList = null;
                    try
                    {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAvailableBalByCardNo(JsonConvert.DeserializeObject<EMI_GetAvailableBalRt>(_t.wInputJson));
                        _rtnList = new List<EMI_GetAvailabelBal>();
                        if (_result == null)
                        {
                            _result = new EMI_GetAvailabelBal();
                        }
                        _rtnList.Add(_result);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(EMI_GetAvailabelBal), __testresultlist);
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
        public void PerformExpenseTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "PerformExpense"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "PerformExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    EMI_SetUsrChipTranWithdraw _rtnList = null;
                    try
                    {
                        if (Func.IsSetUnitTestCase(_t.wType))
                        {
                            using (TransactionScope scope = new TransactionScope())
                            {
                                _rtnList = __info.PerformExpense(JsonConvert.DeserializeObject<EMI_SetUsrChipTranWithdrawRt>(_t.wInputJson));

                                if (_rtnList != null)
                                {
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                }
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(rtnMsg);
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
        public void ReverseExpenseTest()
        {
            if (__testCaseList.Any(x => x.wFunctionName == "ReverseExpense"))
            {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ReverseExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl)
                {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    EMI_SetUsrChipRollBack _rtnList = null;
                    try
                    {
                        if (Func.IsSetUnitTestCase(_t.wType))
                        {
                            using (TransactionScope scope = new TransactionScope())
                            {
                                _rtnList = __info.ReverseExpense(JsonConvert.DeserializeObject<EMI_SetUsrChipRollBackRt>(_t.wInputJson));

                                if (_rtnList != null)
                                {
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                }
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail")
                        {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    catch (Exception _ex)
                    {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail")
                {
                    Assert.Fail(rtnMsg);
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
        public void GetAvailableBalByCardNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAvailableBalByCardNo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                EMI_GetAvailabelBal _rtnList = __info.GetAvailableBalByCardNo(JsonConvert.DeserializeObject<EMI.Models.EMI_GetAvailableBalRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        //[Test()]
        //public void PerformExpenseTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "PerformExpense").ToList();
        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        EMI_SetUsrChipTranWithdraw _rtnList = __info.PerformExpense(JsonConvert.DeserializeObject<EMI.Models.EMI_SetUsrChipTranWithdrawRt>(_t.wInputJson));
        //        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
        //    }
        //    WebAPI_Helper.TestPass(_tcl.Count.ToString());
        //}

        //[Test()]
        //public void ReverseExpenseTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ReverseExpense").ToList();
        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        EMI_SetUsrChipRollBack _rtnList = __info.ReverseExpense(JsonConvert.DeserializeObject<EMI.Models.EMI_SetUsrChipRollBackRt>(_t.wInputJson));
        //        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
        //    }
        //    WebAPI_Helper.TestPass(_tcl.Count.ToString());
        //}          
         */

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}