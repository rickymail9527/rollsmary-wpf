using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using RollsMary.WebAPI.UE.Controllers.V1;
using RollsMary.WebAPI.UE.Models;
using RollsMary.WebAPI.UE.DataContext;
using RollsMary.WebAPI.UE.Models.RequestModels;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.WebAPI.UE.Info.Tests {
    [TestFixture()]
    public class UEv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiUEController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_UE");
                }

                if (__info == null)
                    __info = new ApiUEController();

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

        ///// 
        ///   Lego: Moved 2021-03-05
        /// 
        //////[Test()]
        //////public void GetAgentTest() {
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetAgent")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgent").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            AgentInfoLst _result = null;
        //////            List<AgentInfoLst> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetAgent(_t.wInputJson);
        //////                _rtnList = new List<AgentInfoLst>();
        //////                if (_result != null) {
        //////                    if (_result.wSuccess == true) {
        //////                        _t.wRtnMsg = "OK";
        //////                        _rtnMsg = "OK";
        //////                        _rtnList.Add(_result);
        //////                    } else if (_result.wMsg != null) {
        //////                        _t.wRtnMsg = _result.wMsg;
        //////                        _rtnMsg = _result.wMsg;
        //////                        _rtnList = null;
        //////                    } else {
        //////                        _t.wRtnMsg = "Wrong parameter.";
        //////                        _rtnMsg = "Wrong parameter.";
        //////                        _rtnList = null;
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoLst), __testresultlist);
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
        //////public void GetCodeDictTest() {
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetCodeDict")) {
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCodeDict").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            LookUpLangLst _result = null;
        //////            List<LookUpLangLst> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetCodeDict(_t.wInputJson);
        //////                _rtnList = new List<LookUpLangLst>();
        //////                if (_result != null) {
        //////                    if (_result.wSuccess == true) {
        //////                        _t.wRtnMsg = "OK";
        //////                        _rtnMsg = "OK";
        //////                        _rtnList.Add(_result);
        //////                    } else if (_result.wMsg != null) {
        //////                        _t.wRtnMsg = _result.wMsg;
        //////                        _rtnMsg = _result.wMsg;
        //////                        _rtnList = null;
        //////                    } else {
        //////                        _t.wRtnMsg = "Wrong parameter.";
        //////                        _rtnMsg = "Wrong parameter.";
        //////                        _rtnList = null;
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(AgentInfoLst), __testresultlist);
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
        //////public void GetAgentSMSByPhoneNoBySequenceTest() {
        //////    if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMSByPhoneNoBySequence")) {/*AgentSMSByPhoneNoBySequenceLst*/
        //////        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNoBySequence").ToList();
        //////        DateTime dtStart = DateTime.Now;
        //////        int iTestCaseSeqNo = 1;
        //////        string TestResult = "";
        //////        string errMsg = "";
        //////        foreach (TestCaseModel _t in _tcl) {
        //////            string _rtnMsg = "";
        //////            Stopwatch _sw = Stopwatch.StartNew();
        //////            AgentSMSByPhoneNoBySequenceLst _result = null;
        //////            List<AgentSMSByPhoneNoBySequenceLst> _rtnList = null;
        //////            try {
        //////                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
        //////                    _result = __info.GetAgentSMSByPhoneNoBySequence(_t.wInputJson);
        //////                _rtnList = new List<AgentSMSByPhoneNoBySequenceLst>();
        //////                if (_result != null) {
        //////                    if (_result.wSuccess == true) {
        //////                        _t.wRtnMsg = "OK";
        //////                        _rtnMsg = "OK";
        //////                        _rtnList.Add(_result);
        //////                    } else if (_result.wMsg != null) {
        //////                        _t.wRtnMsg = _result.wMsg;
        //////                        _rtnMsg = _result.wMsg;
        //////                        _rtnList = null;
        //////                    } else {
        //////                        _t.wRtnMsg = "Wrong parameter.";
        //////                        _rtnMsg = "Wrong parameter.";
        //////                        _rtnList = null;
        //////                    }
        //////                }

        //////                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUN_GetAgentSMSByPhoneNoBySequenceResult), __testresultlist);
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

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}