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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetAgentDetails")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentDetails").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetAgentDetails(JsonConvert.DeserializeObject<GetAgentDetailsRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetCageDetails")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCageDetails").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCageDetails(JsonConvert.DeserializeObject<GetCageDetailsRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetCustSummaryByAgent")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustSummaryByAgent").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCustSummaryByAgent(JsonConvert.DeserializeObject<GetCustSummaryByAgentRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetCustSummaryByCage")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustSummaryByCage").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCustSummaryByCage(JsonConvert.DeserializeObject<GetCustSummaryByCageRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetCustSummaryByUpLvlCust")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustSummaryByUpLvlCust").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCustSummaryByUpLvlCust(JsonConvert.DeserializeObject<GetCustSummaryByUpLvlCustRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetTelebetCreditTran")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTelebetCreditTran").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetTelebetCreditTran(JsonConvert.DeserializeObject<GetTelebetCreditTranRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetTelebetWalletBal")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTelebetWalletBal").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetTelebetWalletBal(JsonConvert.DeserializeObject<GetTelebetWalletBalRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetTelebetWalletTran")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTelebetWalletTran").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetTelebetWalletTran(JsonConvert.DeserializeObject<GetTelebetWalletTranRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetUserInfoByActionCode")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUserInfoByActionCode").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetUserInfoByActionCode(JsonConvert.DeserializeObject<GetUserInfoByActionCodeRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "AgentLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AgentLogin").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {
        //////                    _result = __info.AgentLogin(JsonConvert.DeserializeObject<AgentLoginRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "CageLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CageLogin").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {
        //////                    _result = __info.CageLogin(JsonConvert.DeserializeObject<CageLoginRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "UpLvlCustLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "UpLvlCustLogin").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {
        //////                    _result = __info.UpLvlCustLogin(JsonConvert.DeserializeObject<UpLvlCustLoginRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "EditCustPoint")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "EditCustPoint").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.EditCustPoint(JsonConvert.DeserializeObject<EditCustPointRt>(_t.wInputJson));

        //////                        if (_rtnList != null && _rtnList.EditCustMemebetDataList.Count > 0) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "EditCustWinLoss")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "EditCustWinLoss").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.EditCustWinLoss(JsonConvert.DeserializeObject<EditCustWinLossRt>(_t.wInputJson));

        //////                        if (_rtnList != null && _rtnList.RowID > 0) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetAssignPoint")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetAssignPoint").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetAssignPoint(JsonConvert.DeserializeObject<TelebetAssignPointRt>(_t.wInputJson));

        //////                        if (_rtnList != null && _rtnList.TelebetTranDtlRowID > 0) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetPremiumAssignPoint")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetPremiumAssignPoint").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetPremiumAssignPoint(JsonConvert.DeserializeObject<TelebetPremiumAssignPointRt>(_t.wInputJson));

        //////                        if (_rtnList != null && _rtnList.TelebetTranDtlRowID > 0) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "CheckAgentSiteLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAgentSiteLogin").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.CheckAgentSiteLogin(JsonConvert.DeserializeObject<CheckAgentSiteLoginRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "IntCheckTelebetCustomer")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "IntCheckTelebetCustomer").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  
        //////                    _result = __info.IntCheckTelebetCustomer(JsonConvert.DeserializeObject<IntCheckTelebetCustomerRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "SetAgentLoginPw")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAgentLoginPw").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetAgentLoginPw(JsonConvert.DeserializeObject<SetAgentLoginPwRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "NewTelebetCustomer")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "NewTelebetCustomer").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(_t.wInputJson));

        //////                        if (_rtnList != null && _rtnList.RowID > 0) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "UpdateTelebetCustomer")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "UpdateTelebetCustomer").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.UpdateTelebetCustomer(JsonConvert.DeserializeObject<UpdateTelebetCustomerRt>(_t.wInputJson));

        //////                        if (_rtnList != null && _rtnList.RowID > 0) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "ResendPassword")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ResendPassword").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.ResendPassword(JsonConvert.DeserializeObject<ResendPasswordRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "ResetPassword")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ResetPassword").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.ResetPassword(JsonConvert.DeserializeObject<ResetPasswordRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "ChangeZone")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ChangeZone").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.ChangeZone(JsonConvert.DeserializeObject<ChangeZoneRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "EasybetFundInRequest")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "EasybetFundInRequest").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.EasybetFundInRequest(JsonConvert.DeserializeObject<EasybetFundInRequestRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GameOperatorFundInOut")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GameOperatorFundInOut").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.GameOperatorFundInOut(JsonConvert.DeserializeObject<GameOperatorFundInOutRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GameOperatorLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GameOperatorLogin").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.GameOperatorLogin(JsonConvert.DeserializeObject<GameOperatorLoginRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "SetCustomerLoginPw")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCustomerLoginPw").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetCustomerLoginPw(JsonConvert.DeserializeObject<SetCustomerLoginPwRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "OpTelebetMonitoringSMS")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OpTelebetMonitoringSMS").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.OpTelebetMonitoringSMS(JsonConvert.DeserializeObject<OpTelebetMonitoringSMSRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "SetGunnerType")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetGunnerType").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetGunnerType(JsonConvert.DeserializeObject<SetGunnerTypeRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "SetPitGamingInfo")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPitGamingInfo").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SetPitGamingInfo(JsonConvert.DeserializeObject<SetPitGamingInfoRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "StartTeleBettingSMS")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "StartTeleBettingSMS").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.StartTeleBettingSMS(JsonConvert.DeserializeObject<StartTeleBettingSMSRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "SyncGameHistory")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SyncGameHistory").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.SyncGameHistory(JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetCustLogin")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetCustLogin").ToList();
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
        //////                if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.TelebetCustLogin(JsonConvert.DeserializeObject<TelebetCustLoginRt>(_t.wInputJson));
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetExit")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetExit").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetExit(JsonConvert.DeserializeObject<TelebetExitRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetFundInFromEasyBet")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetFundInFromEasyBet").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetFundInFromEasyBet(JsonConvert.DeserializeObject<TelebetFundInFromEasyBetRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetFundInRequest")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetFundInRequest").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetFundInRequest(JsonConvert.DeserializeObject<TelebetFundInRequestRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetFundOut")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetFundOut").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetFundOut(JsonConvert.DeserializeObject<TelebetFundOutRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "TelebetMonitoringSMS")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "TelebetMonitoringSMS").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _rtnList = __info.TelebetMonitoringSMS(JsonConvert.DeserializeObject<TelebetMonitoringSMSRt>(_t.wInputJson));

        //////                        if (_rtnList != null) {
        //////                            _t.wRtnErrCode = 0;
        //////                            _t.wRtnMsg = "OK";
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
        //////    if (__testCaseList.Any(x => x.wFunctionName == "SetTelebetPropsChipTran")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTelebetPropsChipTran").ToList();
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
        //////                if (Func.IsSetUnitTestCase(_t.wType)) {
        //////                    using (TransactionScope scope = new TransactionScope()) {
        //////                        _result = __info.SetTelebetPropsChipTran(JsonConvert.DeserializeObject<SetTelebetPropsChipTranRt>(_t.wInputJson));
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