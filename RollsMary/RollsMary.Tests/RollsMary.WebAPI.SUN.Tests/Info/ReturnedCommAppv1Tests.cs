using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.Infos.Base;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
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
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class ReturnedCommAppv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiReturnedCommissionApplicationController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private static AutoMapperBase _autoMapperBase = new AutoMapperBase();
        private static IAgentApplicationRepository _agentAppRepository = new AgentApplicationRepository(_autoMapperBase);
        private static IReturnedCommissionApplicationRepository _returnCommAppRepository = new ReturnedCommissionApplicationRepository(_autoMapperBase);
        private IReturnedCommissionApplicationService _returnCommAppService = new DomainService.ReturnedCommissionApplication.ReturnedCommissionApplicationService(_returnCommAppRepository, _agentAppRepository);

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_ReturnCommApp");
                }

                if (__info == null)
                    __info = new ApiReturnedCommissionApplicationController(_returnCommAppService, _autoMapperBase);

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetAgentLatestReturnedCommissionApplicationTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLatestReturnedCommissionApplication")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLatestReturnedCommissionApplication").ToList();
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
                            _rtn = __info.GetAgentLatestReturnedCommissionApplication(JsonConvert.DeserializeObject<GetAgentLatestAgentApplicationRt>(_t.wInputJson));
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
        public void GetReturnedCommissionApplicationTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReturnedCommissionApplication")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReturnedCommissionApplication").ToList();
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
                            _rtn = __info.GetReturnedCommissionApplication(JsonConvert.DeserializeObject<GetAgentApplicationRt>(_t.wInputJson));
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
        public void GetReturnedCommissionApplicationPreloadDataTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetReturnedCommissionApplicationPreloadData")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReturnedCommissionApplicationPreloadData").ToList();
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
                            _rtn = __info.GetReturnedCommissionApplicationPreloadData(JsonConvert.DeserializeObject<GetReturnedCommissionAndPenaltyApplicationPreloadDataRt>(_t.wInputJson));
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
        public void CancelReturnedCommissionApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void CreateReturnedCommissionApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void ExamineReturnedCommissionApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void ResubmitReturnedCommissionApplicationTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }


        [Test()]
        public void SetReturnedCommissionApplicationTest() {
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