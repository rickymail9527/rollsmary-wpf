using CRM.Data.Infos.Report;
using CRM.Data;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using CRM.Data.DataContext.ReportDataContext;

namespace CRM.DataTests.Infos.Report {
    [TestFixture()]
    public class ReportInfoTest {
        private List<TestCaseModel> __testCaseList = null;
        //private ReportInfo __info = null;
        private Data.Infos.Report.ExcelReport.ExcelReportInfo __excelInfo = new Data.Infos.Report.ExcelReport.ExcelReportInfo();
        // Store test result and save to DB after all tests finished
        private List<TestResultDtlModel> __testresultlist = null;
        // Store test start time
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;


        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Report", "CRM");

            if (__excelInfo == null)
                __excelInfo = new Data.Infos.Report.ExcelReport.ExcelReportInfo();

            if (__testresultlist == null)
                __testresultlist = new List<TestResultDtlModel>();
            //if (__sGUIDForTestBatchNo == null)
            //    __sGUIDForTestBatchNo = Guid.NewGuid().ToString();

            //if (RollsMary.UnitTest.Global.Func.TestProcessID == "") {
            //    RollsMary.UnitTest.Global.Func.TestProcessID = Guid.NewGuid().ToString();
            //    __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            //} else {
            //    __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            //}
            //__dtTestStartTime = DateTime.Now;
            RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "CRM");
        }

        [Test()]
        public void GetAdvicetReportTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAdvicetReport")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdvicetReport").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptAdviceResult> _rtnList = null;
                    TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __excelInfo.GetRptAdvice(_rt.pXMLFilterStr, _rt.pLang, ref _rtnMsg).ToList();
                        
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptAdviceResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }

            /* List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdvicetReport").ToList();
             int iTestCaseSeqNo = 0;
             foreach (TestCaseModel _t in _tcl) {
                 iTestCaseSeqNo++;
                 string sMessage = "";
                 DateTime dtStart = DateTime.Now;
                 string _rtnMsg = "";
                 Stopwatch _sw = Stopwatch.StartNew();
                 TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                 List<TestReturnModel> _rtnList = new List<TestReturnModel>();                
                 byte[] _rtn = __info.GetAdvicetReport(_rt.pXMLFilterStr, _rt.pLang, ref _rtnMsg);

                 if (_rtn != null) {
                     _rtnList.Add(new TestReturnModel { wType = "Report Data", wStatus = _rtnMsg });
                 }
                 if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                     // Create a test result object to list  
                     sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                     __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                          TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                     Assert.Fail(sMessage);
                 }

                 if (_rtnList.Count == 0) {
                     sMessage = "There is no result output from Stored Procedure [spq].[GetTeamMemberList] by testing input.";

                     __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                     Assert.Fail(sMessage);
                 }

                 sMessage = "Test case is passed";
                 __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                            TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
             }
             Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");*/
        }

        /*
        [Test()]
        public void GetComplaintReportTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintReport").ToList();
            int iTestCaseSeqNo = 0;


            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wInputJson);
                List<TestReturnModel> _rtnList = new List<TestReturnModel>();

                try {
                    using (var dc = this.ReportDataContext) {
                        dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        list = dc.GetRptAdditionalExpenses(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pExpenseType, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                    }
                    pMsg = "OK";
                } catch (Exception e) {
                    pMsg = e.Message;
                    AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptAdditionalExpenses", e);
                }


                byte[] _rtn = __info.GetComplaintReport(_rt.pXMLFilterStr, _rt.pLang, ref _rtnMsg);

                if (_rtn != null) {
                    _rtnList.Add(new TestReturnModel { wType = "Report Data", wStatus = _rtnMsg });
                }
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTeamMemberList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        */

        /// <summary>
        /// This function will run after a test is finished. One test one call.
        /// </summary>
        [NUnit.Framework.TearDown]
        public void AfterEachTest() {
            // Some tests may not have test case. Insert to  __testresultlist if no test case

            if (TestContext.CurrentContext.Result.Message == "Passed: 0Test(s)")
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, DateTime.Now, DateTime.Now, 0, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, 1, "", "", "Fail",
                       "No test case"));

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
