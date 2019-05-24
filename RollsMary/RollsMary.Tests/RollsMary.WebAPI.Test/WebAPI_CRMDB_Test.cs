using System;
using System.Collections.Generic;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using RollsMary.Share.Helper;
using RollsMary.WebAPICRMDB.Controllers.V1;
using RollsMary.WebAPI.CRMDB.Service;
using System.Linq;
using System.Diagnostics;
using Newtonsoft.Json;
using RollsMary.WebAPI.CRMDB.Models;
using RollsMary.WebAPI.CRMDB.DataContext;
using System.Reflection;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_CRMDB_Test {
        /*
        private List<TestCaseModel> __testCaseList = null;
        //private CrmDBWebApiInfo __info = null;

        private ApiCRMDBController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_CRMDB");
                }

                if (__info == null)
                    __info = new ApiCRMDBController();
            }
            catch (System.Exception)
            {

                throw;
            }
        }

        //[Test()]
        //public void Test()
        //{
        //    GetAgentInfoTest<CRMDB_GetAgentInfoRt>("GetAgentInfo");

        //}

        //[Test()]
        //public void GetAgentInfoTest<T_InputRT>(string pFunctionName)
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == pFunctionName).ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();


        //        T_InputRT result = JsonConvert.DeserializeObject<T_InputRT>(_t.wInputJson);

        //        Type thisType = typeof(ApiCRMDBController);
        //        MethodInfo GetMethod = thisType.GetMethod(pFunctionName);
        //        object[] inputParam = new object[] { result };
        //        GetMethod.Invoke(thisType, inputParam);

        //        //T_Output _rtnList = __info.GetAgentInfo(Rt);

        //        //if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //        //    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

        //        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}


        [Test()]
        public void GetAgentInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentInfo _rtnList = __info.GetAgentInfo(JsonConvert.DeserializeObject<CRMDB_GetAgentInfoRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        //2018
        [Test()]
        public void GetAgentRelatedAccountTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelatedAccount").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentRelatedAccountLst _rtnList = __info.GetAgentRelatedAccount(JsonConvert.DeserializeObject<CRMDB_GetAgentRelatedAccountRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentTreeViewTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTreeView").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentTreeViewLst _rtnList = __info.GetAgentTreeView(JsonConvert.DeserializeObject<CRMDB_GetAgentTreeViewRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSCheckInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSCheckIn").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSCheckInLst _rtnList = __info.GetAgentHSCheckIn(JsonConvert.DeserializeObject<CRMDB_GetAgentHSCheckInRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSRolling").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSRollingLst _rtnList = __info.GetAgentHSRolling(JsonConvert.DeserializeObject<CRMDB_GetAgentHSRollingRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSExpense").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSExpenseLst _rtnList = __info.GetAgentHSExpense(JsonConvert.DeserializeObject<CRMDB_GetAgentHSExpenseRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSWinLossTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSWinLoss").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSWinLoss _rtnList = __info.GetAgentHSWinLoss(JsonConvert.DeserializeObject<CRMDB_GetAgentHSWinLossRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentHSCreditTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHSCredit").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentHSCreditLst _rtnList = __info.GetAgentHSCredit(JsonConvert.DeserializeObject<CRMDB_GetAgentHSCreditRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentInHouseSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInHouseSummary").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //WebAPI_CRMDB_TestModel rt = JsonConvert.DeserializeObject<WebAPI_CRMDB_TestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                AgentSummaryPlaceLst _rtnList = __info.GetAgentInHouseSummary(JsonConvert.DeserializeObject<CRMDB_GetAgentInHouseSummaryRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentLastTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLastTran").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentLastTran _rtnList = __info.GetAgentLastTran(JsonConvert.DeserializeObject<CRMDB_GetAgentLastTranRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentCheckInByCageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckInByCage").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentCheckInByCageLst _rtnList = __info.GetAgentCheckInByCage(JsonConvert.DeserializeObject<CRMDB_GetAgentCheckInByCageRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetAgentFollowTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollow").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                CRMDB_GetAgentFollowLst _rtnList = __info.GetAgentFollow(JsonConvert.DeserializeObject<CRMDB_GetAgentFollowRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */
    }
}
