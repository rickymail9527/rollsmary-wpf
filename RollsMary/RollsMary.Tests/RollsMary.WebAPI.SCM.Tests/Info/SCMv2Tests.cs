using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.WebAPI.SCM.Controllers.V2;
using RollsMary.WebAPI.SCM.DataContext;
using RollsMary.WebAPI.SCM.Models.RequestModels;
using RollsMary.WebAPI.SCM.Models.ResponseModels;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Diagnostics;
using System.Transactions;

namespace RollsMary.WebAPI.SCM.Info.Tests {
    [TestFixture()]
    public class SCMv2Tests {
        private List<TestCaseModel> __testCaseList = null;
        private SCMController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SCM_V2");
                }

                if (__info == null)
                    __info = new SCMController();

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
        [Test()]
        public void TelebetCustLoginTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetCustLogin").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<TelebetCustLoginRp> _rtnList = __info.TelebetCustLogin(JsonConvert.DeserializeObject<TelebetCustLoginRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void NewTelebetRollingRequestTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "NewTelebetRollingRequest").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<NewTelebetRollingRequestRp> _rtnList = __info.NewTelebetRollingRequest(JsonConvert.DeserializeObject<NewTelebetRollingRequestRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void NewTelebetCustomerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "NewTelebetCustomer").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<NewTelebetCustomerRp> _rtnList = __info.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUserList").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCustSummaryRp> _rtnList = __info.GetCustSummary(JsonConvert.DeserializeObject<GetCustSummaryRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void CustPlayExitTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CustPlayExit").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<CustPlayExitRp> _rtnList = __info.CustPlayExit(JsonConvert.DeserializeObject<CustPlayExitRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }


        [Test()]
        public void CustFundOutTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CustFundOut").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<CustFundOutRp> _rtnList = __info.CustFundOut(JsonConvert.DeserializeObject<CustFundOutRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }




        [Test()]
        public void CustDailyInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CustDailyInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();

                WebAPI_SCMModel _rt = JsonConvert.DeserializeObject<WebAPI_SCMModel>(_t.wInputJson);
                JsonResult<CustDailyInfoRp> _rtnList = __info.CustDailyInfo(_rt.year_month);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }



        [Test()]
        public void GetTelebetTranInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTelebetTranInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetTelebetTranInfoRp> _rtnList = __info.GetTelebetTranInfo(JsonConvert.DeserializeObject<GetTelebetTranInfoRt>(_t.wInputJson));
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