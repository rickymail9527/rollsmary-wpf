using System;
using System.Collections.Generic;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.CRMDB.Controllers.V1;
using System.Linq;
using System.Diagnostics;
using Newtonsoft.Json;
using System.Reflection;
using RollsMary.WebAPI.TG.Controllers.V1;
using System.Web.Http.Results;
using RollsMary.WebAPI.TG.Models;
using RollsMary.WebAPI.Test.Model;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_TG_Test {
        /*
        private List<TestCaseModel> __testCaseList = null;
        private ApiTGController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_TG");
                }

                if (__info == null)
                    __info = new ApiTGController();
            }
            catch (System.Exception)
            {

                throw;
            }
        }

  

        [Test()]
        public void GetAgentBalTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBal").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                TG_GetAgentBalLst _rtnList = __info.GetAgentBal(JsonConvert.DeserializeObject<TG_GetAgentBalRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetRequestIDRemainTimeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRequestIDRemainTime").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                TG_GetRequestIDRemainTime _rtnList = __info.GetRequestIDRemainTime(JsonConvert.DeserializeObject<TG_GetRequestIDRemainTimeRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */


    }
}
