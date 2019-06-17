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
using RollsMary.WebAPI.CRM.Models;
using RollsMary.WebAPI.EMI.Controllers.V1;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.WebAPI.EMI.Models;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_EMI_Test {

        /*
        private List<TestCaseModel> __testCaseList = null;
        private ApiEMIController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_EMI");
                }

                if (__info == null)
                    __info = new ApiEMIController();
            }
            catch (System.Exception)
            {

                throw;
            }
        }

        [Test()]
        public void GetAvailableBalByCardNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAvailableBalByCardNo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                EMI_GetAvailabelBal _rtnList = __info.GetAvailableBalByCardNo(JsonConvert.DeserializeObject<EMI.Models.EMI_GetAvailableBalRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void PerformExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "PerformExpense").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                EMI_SetUsrChipTranWithdraw _rtnList = __info.PerformExpense(JsonConvert.DeserializeObject<EMI.Models.EMI_SetUsrChipTranWithdrawRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void ReverseExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ReverseExpense").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                EMI_SetUsrChipRollBack _rtnList = __info.ReverseExpense(JsonConvert.DeserializeObject<EMI.Models.EMI_SetUsrChipRollBackRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */

    }
}
