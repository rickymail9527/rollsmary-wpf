using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.SMSOperateDbContext;
using RollsMary.Data.RequestModels.SMSOperateDb;
using RollsMary.DataTests.Models;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.Data.Infos.SMSOperateDb.Tests {
    [TestFixture()]
    public class SMSOperateDbInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private SMSOperateDbInfo __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;
        [TestFixtureSetUp]
        public void Setup() {


            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "SMSOperateDb");
                }

                if (__info == null)
                    __info = new SMSOperateDbInfo();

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
        public void GetOpValue_SMSOperateCustStatus_ByKeyListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 0;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetOpValue_SMSOperateCustStatus_ByKeyList(JsonConvert.DeserializeObject<GetOp_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg); ;

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(WS_OP.OP_GetValue_SMSOperateCustStatusResult), __testresultlist);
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
        public void GetSMSLvlTemplateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSLvlTemplate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvlTemplate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 0;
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
                        if (Func.IsUnitTestCase(_t.wType)) {  // when wType = [STRUCTURE] skip this
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                            List<SMSStage1Model> _lv1List = null;
                            List<SMSStage2Model> _lv2List = null;
                            List<SMSStage3Model> _lv3List = null;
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
        public void GetSMSOperateShareTelLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSMSOperateShareTelLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSOperateShareTelLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 0;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetSMSOperateShareTelLstResult> _rtnList = null;
                    try {

                        TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetSMSOperateShareTelLst(_rt.pSMSTemplateType, _rt.pRowID, _rt.pSectionNo, _rt.pIsUpdateRatio, _rt.pDelCompRIDLst, ref _rtnMsg, _rt.pIsSMSResend);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetSMSOperateShareTelLstResult), __testresultlist);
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