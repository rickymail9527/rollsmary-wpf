using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Models;
using RollsMary.Share.Global.Constants;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;
using System.Web.Http;
using WebAPITestModel = RollsMary.Data.RequestModels.WebApi.WebAPITestModel;
using RollsMary.Data.Infos.Base;
using RollsMary.WebAPI.SUN.DomainService.Agent;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class Generalv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiGeneralController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private static AutoMapperBase _autoMapperBase = new AutoMapperBase();
        private static DocumentRepository _documentRepository = new DocumentRepository(_autoMapperBase);
        private static BaseInfo _baseInfo = new BaseInfo();
        private static IAgentRepository _agentRepository = new AgentRepository(_autoMapperBase);
        private static DocumentService _documentService = new DocumentService(_documentRepository, _baseInfo, _agentRepository, _autoMapperBase);       
        private IOptionListService ApiGeneralController = new DomainService.OptionList.OptionListService();

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_GENERAL");
                }

                if (__info == null)
                    __info = new ApiGeneralController(ApiGeneralController, _documentService);

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        /* No Need to test 
        [Test()]
        public void GetOptionListByTests() {}

        [Test()]
        public void GetOptionListByAgentCodeInTests() {}

        [Test()]
        public void DownloadDocumentTests() {}           

        */

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}