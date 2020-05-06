using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.BNU.Controllers.V1;
using RollsMary.WebAPI.BNU.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace RollsMary.WebAPI.BNU.Info.Tests {
    [TestFixture()]
    public class BNUv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private BNUController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_BNU");
                }

                if (__info == null)
                    __info = new BNUController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void NewCardResultTest() {
            // Set Check
            /*if (__testCaseList.Any(x => x.wFunctionName == "NewCardResult")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "NewCardResult").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    PushDataResultModel _result = null;
                    List<PushDataResultModel> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _result = __info.NewCardResult(JsonConvert.DeserializeObject<NewCardRt>(_t.wInputJson));

                                if (_result != null) {
                                    _t.wRtnErrCode = System.Convert.ToInt32(_result.errCode);
                                    _t.wRtnMsg = _result.errReason;
                                    _rtnMsg = _result.errReason;
                                }
                            }
                        }

                        if (_result != null) {
                            _rtnList = new List<PushDataResultModel>();
                            _rtnList.Add(_result);
                        } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                            _result = new PushDataResultModel();
                            _rtnList = new List<PushDataResultModel>();
                            _rtnList.Add(_result);
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(PushDataResultModel), __testresultlist);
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
            }*/
        }

        [Test()]
        public void ChangeCreditResultTest() {
            // this is Set_Check
            /*
            if (__testCaseList.Any(x => x.wFunctionName == "ChangeCreditResult")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ChangeCreditResult").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    PushDataResultModel _result = null;
                    List<PushDataResultModel> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            using (TransactionScope scope = new TransactionScope()) {
                                _result = __info.ChangeCreditResult(JsonConvert.DeserializeObject<CreditChangeRt>(_t.wInputJson));

                                if (_result != null) {
                                    _t.wRtnErrCode = System.Convert.ToInt32(_result.errCode);
                                    _t.wRtnMsg = _result.errReason;
                                    _rtnMsg = _result.errReason;
                                }
                            }
                        }
                        if (_result != null) {
                            _rtnList = new List<PushDataResultModel>();
                            _rtnList.Add(_result);
                        } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                            _result = new PushDataResultModel();
                            _rtnList = new List<PushDataResultModel>();
                            _rtnList.Add(_result);
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(PushDataResultModel), __testresultlist);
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
            }*/
        }

        [Test()]
        public void UpdateCardProfileTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "UpdateCardProfile")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "UpdateCardProfile").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    PushDataResultModel _result = null;
                    List<PushDataResultModel> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _result = __info.UpdateCardProfile(JsonConvert.DeserializeObject<CardProfileRt>(_t.wInputJson));

                                if (_result != null) {
                                    _t.wRtnErrCode = System.Convert.ToInt32(_result.errCode);
                                    _t.wRtnMsg = _result.errReason;
                                    _rtnMsg = _result.errReason;
                                }
                            }
                        }

                        if (_result != null) {
                            _rtnList = new List<PushDataResultModel>();
                            _rtnList.Add(_result);
                        } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                            _result = new PushDataResultModel();
                            _rtnList = new List<PushDataResultModel>();
                            _rtnList.Add(_result);
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(PushDataResultModel), __testresultlist);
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
        public void GetVersionTest() {
            // Get version
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}