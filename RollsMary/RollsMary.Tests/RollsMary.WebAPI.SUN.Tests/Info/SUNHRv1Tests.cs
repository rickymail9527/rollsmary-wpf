using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using System.Transactions;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class SUNHRv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSUNHRController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        public static string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public static string __cs_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"].ConnectionString;
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        public static string __cs_sunerp = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public static string __cs_api_sunerp = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;
        public static string __cs_rpt_sunerp = ConfigurationManager.ConnectionStrings["SUNERPRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPRptConnectionString"].ConnectionString;


        public SUNDataContext _dc = new SUNDataContext(__cs);
        public SUNDataContext _dc_api = new SUNDataContext(__cs_api);
        public SUNDataContext _dc_api_sunerp = new SUNDataContext(__cs_api_sunerp);
        public SUNDataContext _dc_rpt_sunerp = new SUNDataContext(__cs_rpt_sunerp);

        public SUN_SUNERPDataContext _dc_sun_sunerp = new SUN_SUNERPDataContext(__cs_sunerp);
        public SUN_SUNERPDataContext _dc_api_sun_sunerp = new SUN_SUNERPDataContext(__cs_api_sunerp);
        public SUN_SUNERPDataContext _dc_rpt_sun_sunerp = new SUN_SUNERPDataContext(__cs_rpt_sunerp);

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_HR");
                }

                if (__info == null)
                    __info = new ApiSUNHRController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }


        [Test()]
        public void SetBlackListTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}