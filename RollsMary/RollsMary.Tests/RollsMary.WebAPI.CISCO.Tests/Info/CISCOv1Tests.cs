using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Models;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.CISCO.Controllers.V1;
using RollsMary.WebAPI.CISCO.DataContext;
using RollsMary.WebAPI.CISCO.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.CISCO.Info.Tests {
    [TestFixture()]
    public class CISCOv1Tests {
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
                UnitTest.Data.Repository.InitRepository("SUNERP");  

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_CISCO");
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

        [Test(), Timeout(8000000)]
        public void GetCiscoActionHistoryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCiscoActionHistory")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCiscoActionHistory").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetCiscoActionHistoryResultModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCiscoActionHistory(JsonConvert.DeserializeObject<GetCiscoActionHistoryModel>(_t.InputJson));

                        if (_rtnList != null) {
                            _t.RtnErrCode = System.Convert.ToInt32(_rtnList.Content.code);
                            if (_rtnList.Content.code != "0") {
                                _t.RtnMsg = _rtnList.Content.msg;
                                _rtnMsg = _rtnList.Content.msg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        try { _rtnListfin = _rtnList.Content.data_list.ToList(); } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCiscoActionHistoryResult), __testresultlist);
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
        public void GetCallerInfoTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCallerInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCallerInfo").ToList();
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
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCallerInfo(JsonConvert.DeserializeObject<GetCallerInfoModel>(_t.InputJson));

                        if (_rtnList != null) {
                            _t.RtnErrCode = System.Convert.ToInt32(_rtnList.Content.wCode);
                            if (_rtnList.Content.wCode != "0") {
                                _t.RtnMsg = _rtnList.Content.wMsg;
                                _rtnMsg = _rtnList.Content.wMsg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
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
        public void GetCallerStaffInfoTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCallerStaffInfo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCallerStaffInfo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? pErrCode = 0;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCallerInfo_StaffResultModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetCallerStaffInfo(JsonConvert.DeserializeObject<GetCallerInfo_StaffModel>(_t.InputJson), ref pErrCode, ref _rtnMsg);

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
        public void GetTranslatePwdTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetTranslatePwd")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTranslatePwd").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetTranslatePwdResultModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetTranslatePwd(JsonConvert.DeserializeObject<GetTranslatePwdModel>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.code != "0") {
                                _t.RtnMsg = _rtnList.Content.msg;
                                _rtnMsg = _rtnList.Content.msg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTranslatePwdResultModel), __testresultlist);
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
        public void GetAgentByTelTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetAgentByTel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentByTel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<GetAgentByTelNoRp> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) 
                            _rtnList = __info.GetAgentByTel(JsonConvert.DeserializeObject<GetAgentByTelNoRt>(_t.InputJson));

                        if (_rtnList != null) {
                            if (_rtnList.Content.Code != "0") {
                                _t.RtnMsg = _rtnList.Content.Msg;
                                _rtnMsg = _rtnList.Content.Msg;
                                _rtnList = null;
                            } else {
                                _t.RtnMsg = "OK";
                                _rtnMsg = "OK";
                            }
                        }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentByTelNoModel), __testresultlist);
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
        public void GetAgentOtpTest() {
            // This is Set Check
            //if (__testCaseList.Any(x => x.FunctionName == "GetAgentOtp")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentOtp").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string errMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        object _rtnListfin = null;
            //        JsonResult<GetAgentOtpRp> _rtnList = null;
            //        try {
            //            if (Func.IsSetUnitTestCase(_t.Type))  
            //                using (TransactionScope scope = new TransactionScope()) {
            //                    _rtnList = __info.GetAgentOtp(JsonConvert.DeserializeObject<GetAgentOtpRt>(_t.InputJson));

            //                    if (_rtnList != null) {
            //                        _t.RtnErrCode = System.Convert.ToInt32(_rtnList.Content.Code);
            //                        if (_rtnList.Content.Code != "0") {
            //                            _t.RtnMsg = _rtnList.Content.Msg;
            //                            _rtnMsg = _rtnList.Content.Msg;
            //                            _rtnList = null;
            //                        } else {
            //                            _t.RtnMsg = "OK";
            //                            _rtnMsg = "OK";
            //                        }
            //                    }
            //                }

            //            try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(Finance_SetRequestIdResult), __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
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
        public void ActionPushDeviceNoticeTest() {
            if (__testCaseList.Any(x => x.FunctionName == "ActionPushDeviceNotice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ActionPushDeviceNotice").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<PushDataResultModel> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.ActionPushDeviceNotice(JsonConvert.DeserializeObject<PushDataModel>(_t.InputJson));

                                if (_rtnList != null) {
                                    _t.RtnErrCode = System.Convert.ToInt32(_rtnList.Content.code);
                                    if (_rtnList.Content.code != "0") {
                                        _t.RtnMsg = _rtnList.Content.msg;
                                        _rtnMsg = _rtnList.Content.msg;
                                        _rtnList = null;
                                    } else {
                                        _t.RtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    }
                                }
                            }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(PushDataResultModel), __testresultlist);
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
        public void ActionUpdateStatusTest() {
            if (__testCaseList.Any(x => x.FunctionName == "ActionUpdateStatus")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ActionUpdateStatus").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnListfin = null;
                    JsonResult<UpdateStatusResultModel> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.ActionUpdateStatus(JsonConvert.DeserializeObject<UpdateStatusModel>(_t.InputJson));

                                if (_rtnList != null) {
                                    _t.RtnErrCode = System.Convert.ToInt32(_rtnList.Content.code);
                                    if (_rtnList.Content.code != "0") {
                                        _t.RtnMsg = _rtnList.Content.msg;
                                        _rtnMsg = _rtnList.Content.msg;
                                        _rtnList = null;
                                    } else {
                                        _t.RtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    }
                                }
                            }

                        try { _rtnListfin = _rtnList.Content; } catch { _rtnListfin = _rtnList; };
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnListfin, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(UpdateStatusResultModel), __testresultlist);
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


        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}