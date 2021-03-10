using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.Infos.Base;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DomainService.CreditControl;
using RollsMary.WebAPI.SUN.DomainService.Agent;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using System.Transactions;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class CreditControlv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiCreditControlController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private static AutoMapperBase _autoMapperBase = new AutoMapperBase();
        private static IAgentRepository _agentRepository = new AgentRepository(_autoMapperBase);
        private static BaseInfo _baseInfo = new BaseInfo();
        private static ICreditControlRepository _creditControlRepository = new CreditControlRepository(_autoMapperBase);
        private static DocumentRepository _documentRepository = new DocumentRepository(_autoMapperBase);
        private ICreditControlService _creditControlService = new DomainService.CreditControl.CreditControlService(_creditControlRepository, _documentRepository, _autoMapperBase);
        private IDocumentService _docService = new DomainService.RollsMaryDoc.DocumentService(_documentRepository, _baseInfo, _agentRepository, _autoMapperBase);

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_CreditControl");
                }

                if (__info == null)
                    __info = new ApiCreditControlController(_creditControlService, _docService);

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }



        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}