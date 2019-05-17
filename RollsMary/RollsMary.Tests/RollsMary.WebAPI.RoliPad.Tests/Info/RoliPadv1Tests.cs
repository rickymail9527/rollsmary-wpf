using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.WebAPI.RoliPad.Controllers.V1;
using RollsMary.WebAPI.RoliPad.DataContext;
using RollsMary.WebAPI.RoliPad.Models;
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

namespace RollsMary.WebAPI.RoliPad.Info.Tests {
    [TestFixture()]
    public class RoliPadv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiIPADController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_RoliPad");
                }

                if (__info == null)
                    __info = new ApiIPADController();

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
        public void GetCompListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompList").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCompListRp> _rtnList = __info.GetCompList();
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void RoliPadLoginTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "RoliPadLogin").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetStaffRp> _rtnList = __info.RoliPadLogin(JsonConvert.DeserializeObject<GetLoginRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void RoliPadLogoutTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "RoliPadLogout").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                WsMsg _rtnList = __info.RoliPadLogout(JsonConvert.DeserializeObject<GetLoginRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetLookupRtTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookups").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetLookupListRp> _rtnList = __info.GetLookups(JsonConvert.DeserializeObject<GetLookupRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetLookupLangsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookupLangs").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetLookupListRp> _rtnList = __info.GetLookupLangs(JsonConvert.DeserializeObject<GetLookupRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCountryListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCountryList").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCountryListRp> _rtnList = __info.GetCountryList();
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCountryItemListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCountryItemList").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCountryListRp> _rtnList = __info.GetCountryItemList(JsonConvert.DeserializeObject<GetCountryItemListRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAddressItemListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAddressItemList").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCountryListRp> _rtnList = __info.GetAddressItemList(JsonConvert.DeserializeObject<GetCountryItemListRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void CheckActionCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckActionCode").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetStaffRp> _rtnList = __info.CheckActionCode(JsonConvert.DeserializeObject<CheckAuthCodeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void CheckAuthCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAuthCodeRt").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetStaffRp> _rtnList = __info.CheckAuthCode(JsonConvert.DeserializeObject<CheckAuthCodeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void CheckAgentNoExistTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAgentNoExist").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                WsMsg _rtnList = __info.CheckAgentNoExist(JsonConvert.DeserializeObject<CheckAgentExistCodeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void CheckAgentCodeOldExistTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAgentCodeOldExist").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                WsMsg _rtnList = __info.CheckAgentNoExist(JsonConvert.DeserializeObject<CheckAgentExistCodeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void CheckGroupNoFormatTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckGroupNoFormat").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                WsMsg _rtnList = __info.CheckGroupNoFormat(JsonConvert.DeserializeObject<CheckGroupNoFormatRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void SearchAgentByCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SearchAgentByCode").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<AgentRp> _rtnList = __info.SearchAgentByCode(JsonConvert.DeserializeObject<GetAgentByCodeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void SearchAgentDtlByCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SearchAgentDtlByCode").ToList();
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<AgentDtlRp> _rtnList = __info.SearchAgentDtlByCode(JsonConvert.DeserializeObject<GetAgentByCodeRt>(_t.wInputJson));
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