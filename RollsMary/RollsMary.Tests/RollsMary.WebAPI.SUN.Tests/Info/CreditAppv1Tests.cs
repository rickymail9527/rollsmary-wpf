using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.CreditApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Info.Tests {
    [TestFixture()]
    public class CreditAppv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiCreditApplicationController __info = null;
        private ApiAgentApplicationController __agentInfo = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private static AutoMapperBase _autoMapperBase = new AutoMapperBase();
        private static IAgentApplicationRepository _agentAppRepository = new AgentApplicationRepository(_autoMapperBase);
        private static ICreditApplicationRepository _creditAppRepository = new CreditApplicationRepository(_autoMapperBase);
        private IAgentApplicationService _agentAppService = new AgentApplicationService(_agentAppRepository);
        private ICreditApplicationService _creditAppService = new DomainService.CreditApplication.CreditApplicationService(_creditAppRepository, _agentAppRepository);

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_CREDITAPP");
                }

                if (__info == null) {
                    // IAutoMapper autoMapper = new AutoMapperBase();
                    __info = new ApiCreditApplicationController(_creditAppService, _autoMapperBase);
                }
                if (__agentInfo == null) {
                    IAutoMapper autoMapper = new AutoMapperBase();
                    __agentInfo = new ApiAgentApplicationController(_agentAppService, autoMapper);
                }
                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetTotalCreditApplicationsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTotalCreditApplications")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTotalCreditApplications").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SUNCRMApiResponseBase> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            _rtnList = ((JsonResult<SUNCRMApiResponseBase>)__agentInfo.GetTotalAgentApplications(JsonConvert.DeserializeObject<GetAgentApplicationTotalByStatusRt>(_t.wInputJson)));
                        }

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        //TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditApplicationTotalItemRp), __testresultlist);
                        //if (_testResultDtlModel.wTestResult == "Fail") {
                        //    TestResult = "Fail";
                        //    errMsg = _testResultDtlModel.wTestResultMessage;
                        //}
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
        public void GetCreditApplicationTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditApplication")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditApplication").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SUNCRMApiResponseBase> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            _rtnList = ((JsonResult<SUNCRMApiResponseBase>)__info.GetCreditApplication(JsonConvert.DeserializeObject<GetAgentApplicationRt>(_t.wInputJson)));
                        }

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditApplicationRp), __testresultlist);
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
        public void GetCreditApplicationListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCreditApplicationList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditApplicationList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SUNCRMApiResponseBase> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            _rtnList = ((JsonResult<SUNCRMApiResponseBase>)__agentInfo.GetAgentApplicationList(JsonConvert.DeserializeObject<GetAgentApplicationListByStatusRt>(_t.wInputJson)));
                        }

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == 0) {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMessage != null) {
                                _t.wRtnMsg = _rtnList.Content.wMessage;
                                _rtnMsg = _rtnList.Content.wMessage;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCreditApplicationRp), __testresultlist);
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
        public void GetAgentLatestCreditApplicationTest() {
            // Not use (Date:2020-07-31)
            //if (__testCaseList.Any(x => x.wFunctionName == "GetAgentLatestCreditApplication")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLatestCreditApplication").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string errMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        object _rtnListfin = null;
            //        JsonResult<SUNCRMApiResponseBase> _rtnList = null;
            //        try {
            //            if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
            //                _rtnList = ((JsonResult<SUNCRMApiResponseBase>)__info.GetAgentLatestCreditApplication(JsonConvert.DeserializeObject<GetAgentLatestCreditApplicationRt>(_t.wInputJson)));
            //            }

            //            if (_rtnList != null) {
            //                if (_rtnList.Content.wCode == 0) {
            //                    _t.wRtnMsg = "OK";
            //                    _rtnMsg = "OK";
            //                } else if (_rtnList.Content.wMessage != null) {
            //                    _t.wRtnMsg = _rtnList.Content.wMessage;
            //                    _rtnMsg = _rtnList.Content.wMessage;
            //                    _rtnList = null;
            //                } else {
            //                    _t.wRtnMsg = "Wrong Parameter";
            //                    _rtnMsg = "Wrong Parameter";
            //                    _rtnList = null;
            //                }
            //            }

            //            try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRMApiResponseBase), __testresultlist);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            TestResult = "Fail";
            //            errMsg = _testResultDtlModel.wTestResultMessage;
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(errMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void GetCreditApplicationPreloadDataTest() {
            // Not use (Date:2020-07-30)
            //if (__testCaseList.Any(x => x.wFunctionName == "GetCreditApplicationPreloadData")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditApplicationPreloadData").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string errMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        object _rtnListfin = null;
            //        JsonResult<SUNCRMApiResponseBase> _rtnList = null;
            //        try {
            //            if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
            //                _rtnList = ((JsonResult<SUNCRMApiResponseBase>)__info.GetCreditApplicationPreloadData(JsonConvert.DeserializeObject<GetCreditApplicationPreloadDataRt>(_t.wInputJson)));
            //            }

            //            if (_rtnList != null) {
            //                if (_rtnList.Content.wCode == 0) {
            //                    _t.wRtnMsg = "OK";
            //                    _rtnMsg = "OK";
            //                } else if (_rtnList.Content.wMessage != null) {
            //                    _t.wRtnMsg = _rtnList.Content.wMessage;
            //                    _rtnMsg = _rtnList.Content.wMessage;
            //                    _rtnList = null;
            //                } else {
            //                    _t.wRtnMsg = "Wrong Parameter";
            //                    _rtnMsg = "Wrong Parameter";
            //                    _rtnList = null;
            //                }
            //            }

            //            try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRMApiResponseBase), __testresultlist);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            TestResult = "Fail";
            //            errMsg = _testResultDtlModel.wTestResultMessage;
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(errMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}