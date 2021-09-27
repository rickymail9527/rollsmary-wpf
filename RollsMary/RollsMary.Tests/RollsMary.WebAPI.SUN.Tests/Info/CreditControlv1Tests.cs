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
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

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


        [Test()]
        public void GetAgentCreditHistoryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentCreditHistory")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditHistory").ToList();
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
                            _rtn = __info.GetAgentCreditHistory(JsonConvert.DeserializeObject<GetAgentCreditHistoryRt>(_t.wInputJson));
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
        public void GetCreditControlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl").ToList();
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
                            _rtn = __info.GetCreditControl(JsonConvert.DeserializeObject<GetCreditControlRt>(_t.wInputJson));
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
        public void GetCreditControlAgentDocumentTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlAgentDocument")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentDocument").ToList();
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
                            _rtn = __info.GetCreditControlAgentDocument(JsonConvert.DeserializeObject<GetCreditControlAgentDocumentRt>(_t.wInputJson));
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
        public void GetCreditControlAssetByAgentCodeInTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlAssetByAgentCodeIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAssetByAgentCodeIn").ToList();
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
                            _rtn = __info.GetCreditControlAssetByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlAssetByAgentCodeInRt>(_t.wInputJson));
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
        public void GetCreditControlContactPastResponseTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlContactPastResponse")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContactPastResponse").ToList();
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
                            _rtn = __info.GetCreditControlContactPastResponse(JsonConvert.DeserializeObject<GetCreditControlContactPastResponseRt>(_t.wInputJson));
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
        public void GetCreditControlContactPastSolutionTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditControlContactPastSolution")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContactPastSolution").ToList();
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
                            _rtn = __info.GetCreditControlContactPastSolution(JsonConvert.DeserializeObject<GetCreditControlContactPastSolutionRt>(_t.wInputJson));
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
        public void SetCreditControlTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void SetCreditControlAssetTest() {
            // Skip: Set_Check (Date: 2021-03-11)
        }

        [Test()]
        public void SetDocumentsTest() {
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