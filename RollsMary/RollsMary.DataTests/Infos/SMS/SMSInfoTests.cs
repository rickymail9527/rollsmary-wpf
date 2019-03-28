using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.SMSContext;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Linq;
using SMSEngine;
using SMSEngine.Models;
using RollsMary.DataTests.Models;

namespace RollsMary.Data.Infos.SMS.Tests {
    [TestFixture()]
    public class SMSInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private SMSInfo __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        [TestFixtureSetUp]
        public void Setup() {

            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "SMS");
                }

                if (__info == null)
                    __info = new SMSInfo();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                if (__sGUIDForTestBatchNo == null)
                    __sGUIDForTestBatchNo = Guid.NewGuid().ToString();

                if (RollsMary.UnitTest.Global.Func.TestProcessID == "") {
                    RollsMary.UnitTest.Global.Func.TestProcessID = Guid.NewGuid().ToString();
                    __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
                } else {
                    __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
                }


                __dtTestStartTime = DateTime.Now;

            } catch (System.Exception) {

                throw;
            }
        }
        [Test()]
        public void GetSMSLvl1TemplateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSLvl1Template")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvl1Template").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetSMSLvl1TemplateResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetSMSLvl1Template(JsonConvert.DeserializeObject<GetSMSTemplateRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetSMSLvl1TemplateResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void GetSMSLvl2TemplateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSLvl2Template")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvl2Template").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetSMSLvl2TemplateResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetSMSLvl2Template(JsonConvert.DeserializeObject<GetSMSTemplateRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetSMSLvl2TemplateResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void GetSMSLvl3TemplateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSLvl3Template")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvl3Template").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetSMSLvl3TemplateResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetSMSLvl3Template(JsonConvert.DeserializeObject<GetSMSTemplateRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetSMSLvl3TemplateResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void GetLastRowDataWithNameTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetLastRowDataWithName")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLastRowDataWithName").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    DataTable _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetLastRowDataWithName(JsonConvert.DeserializeObject<GetLastRowDataWithNameRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(DataTable), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void GetDataWithStoredProcedureTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDataWithStoredProcedure")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDataWithStoredProcedure").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    DataTable _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetDataWithStoredProcedure(JsonConvert.DeserializeObject<GetDataWithStoredProcedureRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(DataTable), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void CheckGetTelFromCRMTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "CheckGetTelFromCRM")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckGetTelFromCRM").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    CheckGetTelFromCRMResult _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.CheckGetTelFromCRM(JsonConvert.DeserializeObject<CheckGetTelFromCRMRt>(_t.wInputJson));

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CheckGetTelFromCRMResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void GetUsrSMSTelTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetUsrSMSTel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsrSMSTel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetUsrSMSTelResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetUsrSMSTel(JsonConvert.DeserializeObject<GetUsrSMSTelRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetUsrSMSTelResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        [Test()]
        public void GetMonthlyInterest_MissingSMSTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetMonthlyInterest_MissingSMS")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMonthlyInterest_MissingSMS").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this
                            __info.GetMonthlyInterest_MissingSMS(JsonConvert.DeserializeObject<GetMonthlyInterest_MissingSMSRt>(_t.wInputJson), ref _rtnMsg);
                            if (_rtnMsg == "OK") {
                                TestReturnModel _rtn = new TestReturnModel() { wType = "SP_Return", wStatus = _rtnMsg };
                                List<TestReturnModel> _lst = new List<TestReturnModel>();
                                _lst.Add(_rtn);
                                _rtnList = _lst;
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
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        /*
        [Test()]
        public void GetOpValue_SMSOperateCustStatus_ByKeyListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetOpValue_SMSOperateCustStatus_ByKeyListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetOpValue_SMSOperateCustStatus_ByKeyList(JsonConvert.DeserializeObject<RequestModels.Operate.GetOp_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetOpValue_SMSOperateCustStatus_ByKeyListResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }*/

        [Test()]
        public void GetSMSLvlTemplateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSLvlTemplate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvlTemplate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    TestCaseLvlTemplateModel _rtnList = new TestCaseLvlTemplateModel {
                        wLvl1Lst = new List<SMSStage1Model>(),
                        wLvl2Lst = new List<SMSStage2Model>(),
                        wLvl3Lst = new List<SMSStage3Model>()
                    };
                    try {
                        TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                        List<SMSStage1Model> _lv1List = null;
                        List<SMSStage2Model> _lv2List = null;
                        List<SMSStage3Model> _lv3List = null;

                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this
                            __info.GetSMSLvlTemplate(_rt.pSMSTemplateType, _rt.pRecipientType, _rt.pLang, ref _lv1List, ref _lv2List, ref _lv3List);
                            _rtnList.wLvl1Lst = _lv1List;
                            _rtnList.wLvl2Lst = _lv2List;
                            _rtnList.wLvl3Lst = _lv3List;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(TestCaseLvlTemplateModel));
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void GetSMSLvlTemplate_ManageTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSLvlTemplate_Manage")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvlTemplate_Manage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    TestCaseLvlTemplateModel _rtnList = new TestCaseLvlTemplateModel {
                        wLvl1Lst = new List<SMSStage1Model>(),
                        wLvl2Lst = new List<SMSStage2Model>(),
                        wLvl3Lst = new List<SMSStage3Model>()
                    };
                    try {
                        TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                        List<SMSStage1Model> _lv1List = null;
                        List<SMSStage2Model> _lv2List = null;
                        List<SMSStage3Model> _lv3List = null;
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            __info.GetSMSLvlTemplate_Manage(_rt.pSMSTemplateType, _rt.pRecipientType, _rt.pLang, ref _lv1List, ref _lv2List, ref _lv3List);
                            _rtnList.wLvl1Lst = _lv1List;
                            _rtnList.wLvl2Lst = _lv2List;
                            _rtnList.wLvl3Lst = _lv3List;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(TestCaseLvlTemplateModel));
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }


        /// <summary>
        /// This function will run after all selected test in this class is finished.
        /// </summary>
        [NUnit.Framework.OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["RollsMary.Data.Properties.Settings.RollsMaryRptConnectionString"].ConnectionString, __testProcessID);

        }
    }
}