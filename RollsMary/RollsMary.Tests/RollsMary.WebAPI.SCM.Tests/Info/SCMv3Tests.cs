using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.SCM.Models.RequestModels.V3;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V3;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace RollsMary.WebAPI.SCM.Info.Tests {
    [TestFixture()]
    public class SCMv3Tests {
        private List<TestCaseModel> __testCaseList = null;
        private DataAccessObject __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SCM_V3");
                }

                if (__info == null)
                    __info = new DataAccessObject();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        ///// 
        ///   Lego: Moved 2021-03-05
        /// 
        //////[Test()]
        //////public void GetAgentDetailsTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetAgentDetails")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetAgentDetails").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetAgentDetailsRp _result = null;
        //////            List<GetAgentDetailsRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetAgentDetails(JsonConvert.DeserializeObject<GetAgentDetailsRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetAgentDetailsRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetAgentDetailsRp();
        //////                        _rtnList = new List<GetAgentDetailsRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentDetailsRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetCageDetailsTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetCageDetails")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCageDetails").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetCageDetailsRp _result = null;
        //////            List<GetCageDetailsRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) { // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCageDetails(JsonConvert.DeserializeObject<GetCageDetailsRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetCageDetailsRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetCageDetailsRp();
        //////                        _rtnList = new List<GetCageDetailsRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCageDetailsRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetCustSummaryByAgentTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetCustSummaryByAgent")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustSummaryByAgent").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetCustSummaryByAgentRp _result = null;
        //////            List<GetCustSummaryByAgentRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) { // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCustSummaryByAgent(JsonConvert.DeserializeObject<GetCustSummaryByAgentRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetCustSummaryByAgentRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetCustSummaryByAgentRp();
        //////                        _rtnList = new List<GetCustSummaryByAgentRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCustSummaryByAgentRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetCustSummaryByCageTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetCustSummaryByCage")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustSummaryByCage").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetCustSummaryByCageRp _result = null;
        //////            List<GetCustSummaryByCageRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCustSummaryByCage(JsonConvert.DeserializeObject<GetCustSummaryByCageRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetCustSummaryByCageRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetCustSummaryByCageRp();
        //////                        _rtnList = new List<GetCustSummaryByCageRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCustSummaryByCageRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetCustSummaryByUpLvlCustTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetCustSummaryByUpLvlCust")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCustSummaryByUpLvlCust").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetCustSummaryByUpLvlCustRp _result = null;
        //////            List<GetCustSummaryByUpLvlCustRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) { // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCustSummaryByUpLvlCust(JsonConvert.DeserializeObject<GetCustSummaryByUpLvlCustRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetCustSummaryByUpLvlCustRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetCustSummaryByUpLvlCustRp();
        //////                        _rtnList = new List<GetCustSummaryByUpLvlCustRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCustSummaryByUpLvlCustRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetTelebetCreditTranTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetTelebetCreditTran")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTelebetCreditTran").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetTelebetCreditTranRp _result = null;
        //////            List<GetTelebetCreditTranRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type))  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetTelebetCreditTran(JsonConvert.DeserializeObject<GetTelebetCreditTranRt>(_t.InputJson));
        //////                if (_result != null) {
        //////                    _rtnList = new List<GetTelebetCreditTranRp>();
        //////                    _rtnList.Add(_result);
        //////                } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                    _result = new GetTelebetCreditTranRp();
        //////                    _rtnList = new List<GetTelebetCreditTranRp>();
        //////                    _rtnList.Add(_result);
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTelebetCreditTranRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetTelebetWalletBalTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetTelebetWalletBal")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTelebetWalletBal").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetTelebetWalletBalRp _result = null;
        //////            List<GetTelebetWalletBalRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetTelebetWalletBal(JsonConvert.DeserializeObject<GetTelebetWalletBalRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetTelebetWalletBalRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetTelebetWalletBalRp();
        //////                        _rtnList = new List<GetTelebetWalletBalRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTelebetWalletBalRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetTelebetWalletTranTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetTelebetWalletTran")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTelebetWalletTran").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetTelebetWalletTranRp _result = null;
        //////            List<GetTelebetWalletTranRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetTelebetWalletTran(JsonConvert.DeserializeObject<GetTelebetWalletTranRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetTelebetWalletTranRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetTelebetWalletTranRp();
        //////                        _rtnList = new List<GetTelebetWalletTranRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTelebetWalletTranRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GetUserInfoByActionCodeTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GetUserInfoByActionCode")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetUserInfoByActionCode").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GetUserInfoByActionCodeRp _result = null;
        //////            List<GetUserInfoByActionCodeRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetUserInfoByActionCode(JsonConvert.DeserializeObject<GetUserInfoByActionCodeRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<GetUserInfoByActionCodeRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new GetUserInfoByActionCodeRp();
        //////                        _rtnList = new List<GetUserInfoByActionCodeRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetUserInfoByActionCodeRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void AgentLoginTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "AgentLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "AgentLogin").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            AgentLoginRp _result = null;
        //////            List<AgentLoginRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {
        //////                    _result = __info.AgentLogin(JsonConvert.DeserializeObject<AgentLoginRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<AgentLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new AgentLoginRp();
        //////                        _rtnList = new List<AgentLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentLoginRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void CageLoginTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "CageLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "CageLogin").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            CageLoginRp _result = null;
        //////            List<CageLoginRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {
        //////                    _result = __info.CageLogin(JsonConvert.DeserializeObject<CageLoginRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<CageLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new CageLoginRp();
        //////                        _rtnList = new List<CageLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CageLoginRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void UpLvlCustLoginTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "UpLvlCustLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "UpLvlCustLogin").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            UpLvlCustLoginRp _result = null;
        //////            List<UpLvlCustLoginRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {
        //////                    _result = __info.UpLvlCustLogin(JsonConvert.DeserializeObject<UpLvlCustLoginRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<UpLvlCustLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new UpLvlCustLoginRp();
        //////                        _rtnList = new List<UpLvlCustLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(UpLvlCustLoginRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void EditCustPointTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "EditCustPoint")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "EditCustPoint").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            EditCustPointRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.EditCustPoint(JsonConvert.DeserializeObject<EditCustPointRt>(_t.InputJson));

        //////                        if (_rtnList != null && _rtnList.EditCustMemebetDataList.Count > 0) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void EditCustWinLossTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "EditCustWinLoss")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "EditCustWinLoss").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            EditCustWinLossRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.EditCustWinLoss(JsonConvert.DeserializeObject<EditCustWinLossRt>(_t.InputJson));

        //////                        if (_rtnList != null && _rtnList.RowID > 0) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}


        //////[Test()]
        //////public void TelebetAssignPointTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetAssignPoint")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetAssignPoint").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetAssignPointRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetAssignPoint(JsonConvert.DeserializeObject<TelebetAssignPointRt>(_t.InputJson));

        //////                        if (_rtnList != null && _rtnList.TelebetTranDtlRowID > 0) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetPremiumAssignPointTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetPremiumAssignPoint")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetPremiumAssignPoint").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetPremiumAssignPointRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetPremiumAssignPoint(JsonConvert.DeserializeObject<TelebetPremiumAssignPointRt>(_t.InputJson));

        //////                        if (_rtnList != null && _rtnList.TelebetTranDtlRowID > 0) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void CheckAgentSiteLoginTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "CheckAgentSiteLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "CheckAgentSiteLogin").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            CheckAgentSiteLoginRp _result = null;
        //////            List<CheckAgentSiteLoginRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.CheckAgentSiteLogin(JsonConvert.DeserializeObject<CheckAgentSiteLoginRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<CheckAgentSiteLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new CheckAgentSiteLoginRp();
        //////                        _rtnList = new List<CheckAgentSiteLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(CheckAgentSiteLoginRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void IntCheckTelebetCustomerTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "IntCheckTelebetCustomer")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "IntCheckTelebetCustomer").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            IntCheckTelebetCustomerRp _result = null;
        //////            List<IntCheckTelebetCustomerRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  
        //////                    _result = __info.IntCheckTelebetCustomer(JsonConvert.DeserializeObject<IntCheckTelebetCustomerRt>(_t.InputJson));
        //////                    if (_result != null) {
        //////                        _rtnList = new List<IntCheckTelebetCustomerRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new IntCheckTelebetCustomerRp();
        //////                        _rtnList = new List<IntCheckTelebetCustomerRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(IntCheckTelebetCustomerRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}


        //////[Test()]
        //////public void SetAgentLoginPwTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "SetAgentLoginPw")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetAgentLoginPw").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            SetAgentLoginPwRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetAgentLoginPw(JsonConvert.DeserializeObject<SetAgentLoginPwRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        ////////
        //////// 會出現問題: The partner transaction manager has disabled its support for remote/network transactions
        //////// 因兩個唔同Connection String , TransactionScope 會出事
        ////////        
        //////[Test()]
        //////public void NewTelebetCustomerTest() {
        //////    /*
        //////    if (__testCaseList.Any(x => x.FunctionName == "NewTelebetCustomer")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "NewTelebetCustomer").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            NewTelebetCustomerRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(_t.InputJson));

        //////                        if (_rtnList != null && _rtnList.RowID > 0) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////    */
        //////}



        //////[Test()]
        //////public void UpdateTelebetCustomerTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "UpdateTelebetCustomer")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "UpdateTelebetCustomer").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            UpdateTelebetCustomerRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.UpdateTelebetCustomer(JsonConvert.DeserializeObject<UpdateTelebetCustomerRt>(_t.InputJson));

        //////                        if (_rtnList != null && _rtnList.RowID > 0) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void ResendPasswordTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "ResendPassword")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ResendPassword").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            ResendPasswordRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.ResendPassword(JsonConvert.DeserializeObject<ResendPasswordRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void ResetPasswordTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "ResetPassword")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ResetPassword").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            ResetPasswordRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.ResetPassword(JsonConvert.DeserializeObject<ResetPasswordRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void ChangeZoneTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "ChangeZone")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "ChangeZone").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            ChangeZoneRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.ChangeZone(JsonConvert.DeserializeObject<ChangeZoneRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void EasybetFundInRequestTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "EasybetFundInRequest")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "EasybetFundInRequest").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            EasybetFundInRequestRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.EasybetFundInRequest(JsonConvert.DeserializeObject<EasybetFundInRequestRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GameOperatorFundInOutTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GameOperatorFundInOut")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GameOperatorFundInOut").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GameOperatorFundInOutRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.GameOperatorFundInOut(JsonConvert.DeserializeObject<GameOperatorFundInOutRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void GameOperatorLoginTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "GameOperatorLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GameOperatorLogin").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            GameOperatorLoginRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.GameOperatorLogin(JsonConvert.DeserializeObject<GameOperatorLoginRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void SetCustomerLoginPwTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "SetCustomerLoginPw")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetCustomerLoginPw").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            SetCustomerLoginPwRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetCustomerLoginPw(JsonConvert.DeserializeObject<SetCustomerLoginPwRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void OpTelebetMonitoringSMSTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "OpTelebetMonitoringSMS")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "OpTelebetMonitoringSMS").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            OpTelebetMonitoringSMSRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.OpTelebetMonitoringSMS(JsonConvert.DeserializeObject<OpTelebetMonitoringSMSRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void SetGunnerTypeTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "SetGunnerType")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetGunnerType").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            SetGunnerTypeRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetGunnerType(JsonConvert.DeserializeObject<SetGunnerTypeRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void SetPitGamingInfoTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "SetPitGamingInfo")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetPitGamingInfo").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            SetPitGamingInfoRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetPitGamingInfo(JsonConvert.DeserializeObject<SetPitGamingInfoRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void StartTeleBettingSMSTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "StartTeleBettingSMS")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "StartTeleBettingSMS").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            StartTeleBettingSMSRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.StartTeleBettingSMS(JsonConvert.DeserializeObject<StartTeleBettingSMSRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void SyncGameHistoryTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "SyncGameHistory")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SyncGameHistory").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            SyncGameHistRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SyncGameHistory(JsonConvert.DeserializeObject<SyncGameHistRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetCustLoginTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetCustLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetCustLogin").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetCustLoginRp _result = null;
        //////            List<TelebetCustLoginRp> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.Type)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.TelebetCustLogin(JsonConvert.DeserializeObject<TelebetCustLoginRt>(_t.InputJson));
        //////                    _rtnList = new List<TelebetCustLoginRp>();
        //////                    if (_result != null) {
        //////                        _rtnList = new List<TelebetCustLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                        _result = new TelebetCustLoginRp();
        //////                        _rtnList = new List<TelebetCustLoginRp>();
        //////                        _rtnList.Add(_result);
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(TelebetCustLoginRp), __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    errMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                errMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(errMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetExitTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetExit")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetExit").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetExitRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetExit(JsonConvert.DeserializeObject<TelebetExitRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetFundInFromEasyBetTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetFundInFromEasyBet")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetFundInFromEasyBet").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetFundInFromEasyBetRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetFundInFromEasyBet(JsonConvert.DeserializeObject<TelebetFundInFromEasyBetRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetFundInRequestTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetFundInRequest")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetFundInRequest").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetFundInRequestRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetFundInRequest(JsonConvert.DeserializeObject<TelebetFundInRequestRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetFundOutTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetFundOut")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetFundOut").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetFundOutRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetFundOut(JsonConvert.DeserializeObject<TelebetFundOutRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void TelebetMonitoringSMSTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "TelebetMonitoringSMS")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "TelebetMonitoringSMS").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";

        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            //int? _rtnErrCode = null;
        //////            //string _sGUID = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            TelebetMonitoringSMSRp _rtnList = null;
        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetMonitoringSMS(JsonConvert.DeserializeObject<TelebetMonitoringSMSRt>(_t.InputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.RtnErrCode = 0;
        //////                            _t.RtnMsg = "OK";
        //////                            _rtnMsg = "OK";
        //////                        }
        //////                    }
        //////                }
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        //////[Test()]
        //////public void SetTelebetPropsChipTranTest() {
        //////    if (__testCaseList.Any(x => x.FunctionName == "SetTelebetPropsChipTran")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SetTelebetPropsChipTran").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string rtnMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            int? _rtnErrCode = null;
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            SetTelebetPropsChipTranRp _result = null;
        //////            List<SetTelebetPropsChipTranRp> _rtnList = null;

        //////            try {
        //////                if (Func.IsSetUnitTestCase(_t.Type)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _result = __info.SetTelebetPropsChipTran(JsonConvert.DeserializeObject<SetTelebetPropsChipTranRt>(_t.InputJson));
        //////                        if (_result != null) {
        //////                            _rtnList = new List<SetTelebetPropsChipTranRp>();
        //////                            _rtnList.Add(_result);
        //////                        } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
        //////                            _result = new SetTelebetPropsChipTranRp();
        //////                            _rtnList = new List<SetTelebetPropsChipTranRp>();
        //////                            _rtnList.Add(_result);
        //////                        }
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                if (_testResultDtlModel.wTestResult == "Fail") {
        //////                    TestResult = "Fail";
        //////                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////                }
        //////            } catch (Exception _ex) {
        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //////                //__testresultlist.Add(_testResultDtlModel);
        //////                TestResult = "Fail";
        //////                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //////            }
        //////            iTestCaseSeqNo++;
        //////        }
        //////        if (TestResult == "Fail") {
        //////            Assert.Fail(rtnMsg);
        //////        } else {
        //////            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //////        }
        //////    } else {
        //////        Stopwatch _sw = Stopwatch.StartNew();
        //////        string msg = "No insert record into qa.mUnitTest table for testing.";
        //////        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
        //////        Assert.Fail(msg);
        //////    }
        //////}

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}