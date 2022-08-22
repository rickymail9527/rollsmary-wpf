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
using RollsMary.WebAPI.CRM.Models;
using RollsMary.WebAPIEMI.Controllers.V1;
using RollsMary.WebAPI.LIMO.Models;
using RollsMary.WebAPILIMO.Controllers.V1;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_LIMO_Test {
        /*
        private List<TestCaseModel> __testCaseList = null;
        private ApiLIMOController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_LIMO");
                }

                if (__info == null)
                    __info = new ApiLIMOController();
            }
            catch (System.Exception)
            {

                throw;
            }
        }

        //[Test()]
        //public void SyncExpenseTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SyncExpense").ToList();
        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        LIMO_ExpenSync _rtnList = __info.SyncExpense(JsonConvert.DeserializeObject<LIMO_SetExpRt>(_t.wInputJson));
        //        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
        //    }
        //    WebAPI_Helper.TestPass(_tcl.Count.ToString());
        //}

        [Test()]
        public void AgentSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AgentSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_AgentInfo _rtnList = __info.AgentSummary(JsonConvert.DeserializeObject<LIMO_GetAgentRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustomerProfileTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerProfile").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_CustomerProfileList _rtnList = __info.GetCustomerProfile(JsonConvert.DeserializeObject<LIMO_GetCustomerProfileRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustomerProfileByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerProfileByAgentCodeIn").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_CustomerProfileByAgentCodeInList _rtnList = __info.GetCustomerProfileByAgentCodeIn(JsonConvert.DeserializeObject<LIMO_GetCustomerProfileByAgentCodeInRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCustomerDailyRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerDailyRolling").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_CustomerDailyRollingList _rtnList = __info.GetCustomerDailyRolling(JsonConvert.DeserializeObject<LIMO_GetCustomerDailyRollingRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetPointCommInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointCommInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_GetPointCommInfoList _rtnList = __info.GetPointCommInfo(JsonConvert.DeserializeObject<LIMO_GetPointCommInfoRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetLimoOrderMaxUpdDtTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLimoOrderMaxUpdDt").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                LIMO_GetLimoOrderMaxUpdDt _rtnList = __info.GetLimoOrderMaxUpdDt();
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */

    }
}
