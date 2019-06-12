using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System.Collections.Generic;
using RollsMary.WebAPI.Test.Model;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.CISCO.Controllers.V1;
using System.Diagnostics;
using System.Web.Http.Results;
using Newtonsoft.Json;
using System.Linq;
using RollsMary.Share.Models;
using RollsMary.WebAPI.CISCO.Models;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_CISCO_Test {
        private List<TestCaseModel> __testCaseList = null;
        private MainController __info = null;
        /*
        [TestFixtureSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_CISCO");
                }

                if (__info == null)
                    __info = new MainController();
            }
            catch (System.Exception)
            {

                throw;
            }

        }

        [Test()]
        public void ActionPushDeviceNoticeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AccountOverview2015").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<PushDataResultModel> _rtnList = __info.ActionPushDeviceNotice(JsonConvert.DeserializeObject<PushDataModel>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCiscoActionHistoryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCiscoActionHistory").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCiscoActionHistoryResultModel> _rtnList = __info.GetCiscoActionHistory(JsonConvert.DeserializeObject<GetCiscoActionHistoryModel>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCallerInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                JsonResult<GetCallerInfoResultModel> _rtnList = __info.GetCallerInfo(JsonConvert.DeserializeObject<GetCallerInfoModel>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCallerStaffInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerStaffInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? pErrCode = 0;

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCallerInfo_StaffResultModel> _rtnList = __info.GetCallerStaffInfo(JsonConvert.DeserializeObject<GetCallerInfo_StaffModel>(_t.wInputJson), ref pErrCode, ref _rtnMsg);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */

    }
}
