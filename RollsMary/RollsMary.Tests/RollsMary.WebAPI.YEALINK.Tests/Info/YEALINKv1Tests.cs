using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.YEALINK.Controllers.V1;
using RollsMary.WebAPI.YEALINK.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.YEALINK.Info.Tests {
    [TestFixture()]
    public class YEALINKv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private MainController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_YEALINK");
                }

                if (__info == null)
                    __info = new MainController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void GetCallerInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCallerInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetCallerInfoResultModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCallerInfo(JsonConvert.DeserializeObject<GetCallerInfoModel>(_t.wInputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.wCode == "0") {
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else if (_rtnList.Content.wMsg != null) {
                                _t.wRtnMsg = _rtnList.Content.wMsg;
                                _rtnMsg = _rtnList.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _t.wRtnMsg = "Wrong Parameter";
                                _rtnMsg = "Wrong Parameter";
                                _rtnList = null;
                            }
                        }

                        try { _rtnListfin = _rtnList.Content.GetCallerInfoDataLst; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCallerInfoResultModel), __testresultlist);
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
            //Get version
        }


        [Test()]
        public void GetCallerStaffInfoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCallerStaffInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerStaffInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCallerInfo_StaffResultModel> _rtnList = null;
                    int? pErrCode = 0;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCallerStaffInfo(JsonConvert.DeserializeObject<GetCallerInfo_StaffModel>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCallerInfo_StaffResultModel), __testresultlist);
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
        public void SetAppSIPTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetAppSIP")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAppSIP").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    Share.Helper.APIMsg _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetAppSIP(JsonConvert.DeserializeObject<SetAppSIPModel>(_t.wInputJson));
                                if (_rtnList != null) {
                                    if (_rtnList.code == "0") {
                                        _t.wRtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else if (_rtnList.msg != null) {
                                        _t.wRtnMsg = _rtnList.msg;
                                        _rtnMsg = _rtnList.msg;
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

        /*
        [Test()]
        public void GetCallerInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCallerInfoModel _rp = JsonConvert.DeserializeObject<GetCallerInfoModel>(_t.wInputJson);
                JsonResult<GetCallerInfoResultModel> _rtnList = __info.GetCallerInfo(_rp);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetCallerStaffInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCallerStaffInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _pErrCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                GetCallerInfo_StaffModel _rp = JsonConvert.DeserializeObject<GetCallerInfo_StaffModel>(_t.wInputJson);
                List<GetCallerInfo_StaffResultModel> _rtnList = __info.GetCallerStaffInfo(_rp, ref _pErrCode, ref _rtnMsg);
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

          
         */

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}