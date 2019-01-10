using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.RequestModels.SMSOperateDb;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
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
        public void GetOpValue_SMSOperateCustStatus_ByKeyListTestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyListTest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyListTest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 0;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> _rtnList = null;
                    try {
                        _rtnList = __info.GetOpValue_SMSOperateCustStatus_ByKeyList(JsonConvert.DeserializeObject<GetOp_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg); ;
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
                        __testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
                        __testresultlist.Add(_testResultDtlModel);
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