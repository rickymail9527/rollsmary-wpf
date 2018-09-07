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
using RollsMary.WebAPI.SCM.Controllers.V2;
using System.Web.Http.Results;
using RollsMary.WebAPI.Test.Model;
using RollsMary.WebAPI.SCM.Models.ResponseModels;
using RollsMary.WebAPI.SCM.Models.RequestModels;

namespace RollsMary.WebAPI.Test
{
    [TestFixture()]
    public class WebAPI_SCM_Test
    {
        private List<TestCaseModel> __testCaseList = null;
        private SCMController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SCM");
                }

                if (__info == null)
                    __info = new SCMController();
            }
            catch (System.Exception)
            {
                throw;
            }
        }

  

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

        
     

    }
}
