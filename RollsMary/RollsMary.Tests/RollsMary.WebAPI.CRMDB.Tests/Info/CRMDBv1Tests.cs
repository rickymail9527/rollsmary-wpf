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
        //[Test()]
        //public void Test()
        //{
        //    GetAgentInfoTest<CRMDB_GetAgentInfoRt>("GetAgentInfo");

        //}

        //[Test()]
        //public void GetAgentInfoTest<T_InputRT>(string pFunctionName)
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == pFunctionName).ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();


        //        T_InputRT result = JsonConvert.DeserializeObject<T_InputRT>(_t.wInputJson);

        //        Type thisType = typeof(ApiCRMDBController);
        //        MethodInfo GetMethod = thisType.GetMethod(pFunctionName);
        //        object[] inputParam = new object[] { result };
        //        GetMethod.Invoke(thisType, inputParam);

        //        //T_Output _rtnList = __info.GetAgentInfo(Rt);

        //        //if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //        //    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

        //        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}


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