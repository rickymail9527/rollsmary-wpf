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
using RollsMary.WebAPI.YEALINK.Controllers.V1;
using System.Web.Http.Results;
using RollsMary.WebAPI.TG.Models;
using RollsMary.WebAPI.Test.Model;
using RollsMary.WebAPI.UO.Models;
using System.Net.Http;
using RollsMary.WebAPI.YEALINK.Models;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_YEALINK_Test {
        /*
        private List<TestCaseModel> __testCaseList = null;
        private MainController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_YEALINK");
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
        public void GetCallerInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCallerInfoModel _rp = JsonConvert.DeserializeObject<GetCallerInfoModel>(_t.wInputJson);
                JsonResult<GetCallerInfoResultModel> _rtnList = __info.GetCallerInfo(_rp);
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
                int? _pErrCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                GetCallerInfo_StaffModel _rp = JsonConvert.DeserializeObject<GetCallerInfo_StaffModel>(_t.wInputJson);
                List<GetCallerInfo_StaffResultModel> _rtnList = __info.GetCallerStaffInfo(_rp, ref _pErrCode, ref _rtnMsg);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */



    }
}
