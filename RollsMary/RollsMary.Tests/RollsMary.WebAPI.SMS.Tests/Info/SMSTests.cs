//using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
//using RollsMary.WebAPI.SMS;
//using RollsMary.WebAPI.SMS.Models.RequestModels;
//using RollsMary.WebAPI.SMS.DataContext;
using RollsMary.WebAPI.SMS.Controllers.V1;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;
using RollsMary.WebAPI.SMS.Models;
using RollsMary.WebAPI.SMS.DataContext;

namespace RollsMary.WebAPI.SMS.Info.Tests {
    [TestFixture()]
    public class SMSTests {
        private List<TestCaseModel> __testCaseList = null;
        private ApiSMSController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARY1");
                UnitTest.Data.Repository.InitRepository("ROLLSMARYAPI");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_SMS");
                }

                if (__info == null)
                    __info = new ApiSMSController();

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

        [Test()]
        public void GetAgentSMSByPhoneNoBySequenceAllGrpTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMSByPhoneNoBySequenceAllGrp")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNoBySequenceAllGrp").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSByPhoneNoBySequenceAllGrpLst _result = null;
                    List<AgentSMSByPhoneNoBySequenceAllGrpLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNoBySequenceAllGrp(_t.wInputJson);
                            if (_result != null) {
                                _rtnList = new List<AgentSMSByPhoneNoBySequenceAllGrpLst>();
                                _rtnList.Add(_result);
                            } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                                _result = new AgentSMSByPhoneNoBySequenceAllGrpLst();
                                _rtnList = new List<AgentSMSByPhoneNoBySequenceAllGrpLst>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult), __testresultlist);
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
        public void GetAgentSMSByPhoneNoBySequenceTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentSMSByPhoneNoBySequence")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSMSByPhoneNoBySequence").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    AgentSMSByPhoneNoBySequenceLst _result = null;
                    List<AgentSMSByPhoneNoBySequenceLst> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this 
                            _result = __info.GetAgentSMSByPhoneNoBySequence(_t.wInputJson);
                            if (_result != null) {
                                _rtnList = new List<AgentSMSByPhoneNoBySequenceLst>();
                                _rtnList.Add(_result);
                            } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                                _result = new AgentSMSByPhoneNoBySequenceLst();
                                _rtnList = new List<AgentSMSByPhoneNoBySequenceLst>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUN_GetAgentSMSByPhoneNoBySequenceResult), __testresultlist);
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
        public void SetXxxxTest() {
            //if (__testCaseList.Any(x => x.wFunctionName == "UpdateTelebetCustomer")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "UpdateTelebetCustomer").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";

            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        //int? _rtnErrCode = null;
            //        //string _sGUID = null;
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        UpdateTelebetCustomerRp _rtnList = null;
            //        try {
            //            if (Func.IsSetUnitTestCase(_t.wType)) {
            //                using (TransactionScope scope = new TransactionScope()) {
            //                    _rtnList = __info.UpdateTelebetCustomer(JsonConvert.DeserializeObject<UpdateTelebetCustomerRt>(_t.wInputJson));

            //                    if (_rtnList != null && _rtnList.RowID > 0) {
            //                        _t.wRtnErrCode = 0;
            //                        _t.wRtnMsg = "OK";
            //                        _rtnMsg = "OK";
            //                    }
            //                }
            //            }
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            TestResult = "Fail";
            //            rtnMsg = _testResultDtlModel.wTestResultMessage;
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(rtnMsg);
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