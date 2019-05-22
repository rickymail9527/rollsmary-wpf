using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.WebAPI.SC.Controllers.V1;
using RollsMary.WebAPI.SC.DataContext;
using RollsMary.WebAPI.SC.Models;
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
        public void GetRequestIDRemainTimeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRequestIDRemainTime").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetRequestIDRemainTime _rtnList = __info.GetRequestIDRemainTime(JsonConvert.DeserializeObject<SC_GetRequestIDRemainTimeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetServiceCounterTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCounter").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetServiceCounterRtn _rtnList = __info.GetServiceCounter(JsonConvert.DeserializeObject<SC_GetServiceCounterRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetDepartmentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDepartment").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetDepartmentRtn _rtnList = __info.GetDepartment(JsonConvert.DeserializeObject<SC_GetDepartmentRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetUserListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUserList").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetUserListRtn _rtnList = __info.GetUserList(JsonConvert.DeserializeObject<SC_GetUserListRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAdviceTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdviceType").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetAdviceTypeRtn _rtnList = __info.GetAdviceType(JsonConvert.DeserializeObject<SC_GetAdviceTypeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }


        [Test()]
        public void GetTaskSheetTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetType").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetTaskSheetTypeRtn _rtnList = __info.GetTaskSheetType(JsonConvert.DeserializeObject<SC_GetTaskSheetTypeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }




        [Test()]
        public void GetCompanyListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompanyList").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetCompanyListRtn _rtnList = __info.GetCompanyList(JsonConvert.DeserializeObject<SC_GetCompanyListRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }



        [Test()]
        public void GetComplaintTypeAndChannelTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintTypeAndChannel").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetComplaintTypeAndChannelRtn _rtnList = __info.GetComplaintTypeAndChannel(JsonConvert.DeserializeObject<SC_GetComplaintTypeAndChannelRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }


        [Test()]
        public void GetGrpAdviceAndReqTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetGrpAdviceAndReq").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetGrpAdviceAndReqRtn _rtnList = __info.GetGrpAdviceAndReq(JsonConvert.DeserializeObject<SC_GetAdviceAndReqRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }


        [Test()]
        public void GetComplaintAndFollowTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintAndFollow").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetComplaintAndFollowRtn _rtnList = __info.GetComplaintAndFollow(JsonConvert.DeserializeObject<SC_GetComplaintRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCompPerformanceInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompPerformanceInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                WebAPI_SCModel _rt = JsonConvert.DeserializeObject<WebAPI_SCModel>(_t.wInputJson);
                SC_GetCompPerformanceInfoRtn _rtnList = __info.GetCompPerformanceInfo(_rt.year_month);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCompPerformanceInfoOverviewTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompPerformanceInfoOverview").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                WebAPI_SCModel _rt = JsonConvert.DeserializeObject<WebAPI_SCModel>(_t.wInputJson);
                SC_GetCompPerformanceInfoOverviewRtn _rtnList = __info.GetCompPerformanceInfoOverview(_rt.year_month);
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