using NUnit.Framework;
using Newtonsoft.Json;
using Rollsmary.WebAPI.Route.Controllers.V1;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using Rollsmary.WebAPI.Route.Models.ApiSUNERP;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;


namespace RollsMary.WebAPI.Route.Info.Tests {
    [TestFixture()]
    public class Routev1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiRouteController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        private readonly int FromBody;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_Route");
                }

                if (__info == null)
                    __info = new  ApiRouteController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetVersionTest() {
            //Get version
        }

        //    [Test()]
        //    public void LoggingTest {
        //        private method
        //    }


        [Test()]
        public void GetUserInfoByActionCodeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetUserInfoByActionCode")) {          
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUserInfoByActionCode").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    // GetUserInfoByActionCodeRp _result = null;
                    object _rtnList = null;
                    JsonResult<GetUserInfoByActionCodeRp> _rtnLst = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            _rtnLst = __info.GetUserInfoByActionCode(JsonConvert.DeserializeObject<GetUserInfoByActionCodeRt>(_t.wInputJson));

                            if (_rtnLst != null) {
                                if (_rtnLst.Content != null) {
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                    List<GetUserInfoByActionCodeRp>  _rtn = new List<GetUserInfoByActionCodeRp>();
                                    _rtn.Add(_rtnLst.Content);
                                    _rtnList = _rtn;
                                } else if (_rtnLst.Content.wMessage != null) {
                                    _t.wRtnMsg = _rtnLst.Content.wMessage;
                                    _rtnMsg = _rtnLst.Content.wMessage;
                                    _rtnLst = null;
                                } else {
                                    _t.wRtnMsg = "Wrong Parameter";
                                    _rtnMsg = "Wrong Parameter";
                                    _rtnLst = null;
                                }
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetUserInfoByActionCodeRp), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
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
        public void SetTurnoverTranBetHistTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetTurnoverTranBetHist")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTurnoverTranBetHist").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<SetTurnoverTranBetHistRp> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetTurnoverTranBetHist(JsonConvert.DeserializeObject<SetTurnoverTranBetHistRt[]>(_t.wInputJson));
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
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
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

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}