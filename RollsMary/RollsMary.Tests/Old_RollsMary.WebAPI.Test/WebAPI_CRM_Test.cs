using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System.Collections.Generic;
using RollsMary.WebAPI.Test.Model;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using RollsMary.Share.Helper;
using RollsMary.WebAPICRM.Controllers.V1;
using System.Diagnostics;
using RollsMary.WebAPI.CRM.Models;
using Newtonsoft.Json;
using RollsMary.Data.RequestModels.WebApi;
using System.Linq;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_CRM_Test {
        /*
        private List<TestCaseModel> __testCaseList = null;
       private ApiCRMController __info = null;

        
        [TestFixtureSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_CRM");
                }

                if (__info == null)
                    __info = new ApiCRMController();
            }
            catch (System.Exception)
            {

                throw;
            }

        }

        [Test()]
        public void AccountContact2015()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AccountOverview2015").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRM_AgentSummaryLst _rtnList = __info.AccountOverview2015(JsonConvert.DeserializeObject<CRM_AgentRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void AccountOverview2015Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AccountContact2015").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRM_AgentInfo _rtnList = __info.AccountContact2015(JsonConvert.DeserializeObject<CRM_AgentRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void AccountPointBal2015Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AccountPointBal2015").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRM_AgentExpDrinkLst _rtnList = __info.AccountPointBal2015(JsonConvert.DeserializeObject<CRM_GetExpDrinkRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        //[Test()]
        //public void SyncExpense2015Test()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SyncExpense2015").ToList();
        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        CRM_ExpenSync _rtnList = __info.SyncExpense2015(JsonConvert.DeserializeObject<CRM_SetExpRt>(_t.wInputJson));
        //        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
        //    }
        //    WebAPI_Helper.TestPass(_tcl.Count.ToString());
        //}

        [Test()]
        public void AgentBalRollingMthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AgentBalRollingMth").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRM_AgentBalRollingMthLst _rtnList = __info.AgentBalRollingMth(JsonConvert.DeserializeObject<CRM_GetAgentBalRollingMthRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */

    }
}
