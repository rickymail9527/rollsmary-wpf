using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Data.RequestModels.OperateDb;
using RollsMary.Share.Models.Operate;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.Data.Infos.OpWSDb.Tests {
    [TestFixture()]
    public class OpWSDbInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OpWSDbInfo __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {

            //try {
            //    UnitTest.Data.Repository.InitRepository("ROLLSMARY_OPERATE");

            //    if (__testCaseList == null) {
            //        __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "OpWSDb");
            //    }

            //    if (__info == null)
            //        __info = new OpWSDbInfo();

            //    if (__testresultlist == null)
            //        __testresultlist = new List<TestResultDtlModel>();

            //    RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            //} catch (System.Exception) {

            //    throw;
            //}
        }


        /// <summary>
        /// This function will run after all selected test in this class is finished.
        /// </summary>
        [OneTimeTearDown]
        public void AfterAllTest() {
            ////Save result to DB.
            //Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
            //    System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}