using System;
using System.Collections.Generic;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using RollsMary.Share.Helper;
using RollsMary.WebAPICRMDB.Controllers.V1;
using System.Linq;
using System.Diagnostics;
using Newtonsoft.Json;
using System.Reflection;
using RollsMary.WebAPI.SC.Controllers.V1;
using System.Web.Http.Results;
using RollsMary.WebAPI.SC.Models;
using RollsMary.WebAPI.SC.Models.RequestModel;
using RollsMary.WebAPI.SC.DataContext.RequestModel;
using RollsMary.WebAPI.Test.Model;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_SC_Test {

        /*
        private List<TestCaseModel> __testCaseList = null;
        private ApiSCController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SC");
                }

                if (__info == null)
                    __info = new ApiSCController();
            }
            catch (System.Exception)
            {

                throw;
            }
        }

  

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

    }
}
