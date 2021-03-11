using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.Infos.Base;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DomainService.AccountApplication;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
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
    public class AccountAppv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiAccountApplicationController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private static AutoMapperBase _autoMapperBase = new AutoMapperBase();
        private static IAccountApplicationRepository _accAppRepository = new AccountApplicationRepository(_autoMapperBase);
        private static IAgentApplicationRepository _agentAppRepository = new AgentApplicationRepository(_autoMapperBase);
        private IAccountApplicationService _accAppService = new DomainService.AccountApplication.AccountApplicationService(_accAppRepository, _agentAppRepository);

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_AccountApp");
                }

                if (__info == null)
                    __info = new ApiAccountApplicationController(_accAppService, _autoMapperBase);

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }


        [Test()]
        public void GetAccountApplicationTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAccountApplication")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAccountApplication").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    IHttpActionResult _rtn = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            _rtn =  __info.GetAccountApplication(JsonConvert.DeserializeObject<GetAgentApplicationRt>(_t.wInputJson));
                        }

                        if (_rtn != null) {
                            _rtnList = ((JsonResult<Models.ApiSUNCRM.SUNCRMApiResponseBase>)_rtn).Content;                           
                            _t.wRtnMsg = "OK";
                            _rtnMsg = "OK";                            
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void GetAgentLatestAccountApplicationTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLatestAccountApplication")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLatestAccountApplication").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    IHttpActionResult _rtn = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            _rtn = __info.GetAgentLatestAccountApplication(JsonConvert.DeserializeObject<GetAgentLatestAgentApplicationRt>(_t.wInputJson));
                        }

                        if (_rtn != null) {
                            _rtnList = ((JsonResult<Models.ApiSUNCRM.SUNCRMApiResponseBase>)_rtn).Content;
                            _t.wRtnMsg = "OK";
                            _rtnMsg = "OK";
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void CancelAccountApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void CreateAccountApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void ExamineAccountApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void ResubmitAccountApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

                [Test()]
        public void SetAccountApplicationTest() {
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