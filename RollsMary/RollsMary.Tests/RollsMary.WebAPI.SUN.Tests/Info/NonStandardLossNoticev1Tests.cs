using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.Infos.Base;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SUN.Controllers.V1;
using RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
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
    public class NonStandardLossNoticev1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiNonStandardLossNoticeController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private static AutoMapperBase _autoMapperBase = new AutoMapperBase();
        private static INonStandardLossNoticeRepository _nonStdLossNoticeRepository = new NonStandardLossNoticeRepository(_autoMapperBase);
        private static DocumentRepository _documentRepository = new DocumentRepository(_autoMapperBase);
        private INonStandardLossNoticeService _nonStdLossNoticeService = new DomainService.NonStandardLossNotice.NonStandardLossNoticeService(_nonStdLossNoticeRepository, _autoMapperBase);

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SUN_NonStdLossNotice");
                }

                if (__info == null)
                    __info = new ApiNonStandardLossNoticeController(_nonStdLossNoticeService);

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetNonStandardLossNoticeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetNonStandardLossNotice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNonStandardLossNotice").ToList();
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
                            _rtn = __info.GetNonStandardLossNotice(JsonConvert.DeserializeObject<GetNonStandardLossNoticeRt>(_t.wInputJson));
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
        public void GetNonStandardLossNoticeListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetNonStandardLossNoticeList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNonStandardLossNoticeList").ToList();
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
                            _rtn = __info.GetNonStandardLossNoticeList(JsonConvert.DeserializeObject<GetNonStandardLossNoticeListByStatusRt>(_t.wInputJson));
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
        public void GetTotalNonStandardLossNoticesTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTotalNonStandardLossNotices")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTotalNonStandardLossNotices").ToList();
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
                            _rtn = __info.GetTotalNonStandardLossNotices(JsonConvert.DeserializeObject<GetNonStandardLossNoticeTotalByStatusRt>(_t.wInputJson));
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
        public void SetNonStandardLossNoticeTest() {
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