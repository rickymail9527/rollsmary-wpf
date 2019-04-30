using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.Helpers;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Runtime.Serialization;

namespace CRM.Data.Infos.Report.ExcelReport.Tests {
    [TestFixture()]
    public class AdditionalExpensesReportTests {

        private string crmConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["CRM.Data.Properties.Settings.RollsMaryRptConnectionString"].ConnectionString;
        ReportDataContext ReportDataContext;
        private List<TestCaseModel> __testCaseList = null;
        // Store test result and save to DB after all test finished.
        private List<TestResultDtlModel> __testresultlist = null;
        // Store the test start date time 
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;     

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Booking", "CRM");
            ReportDataContext = new ReportDataContext(crmConnectionString);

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

        //[Test()]
        //public void AdditionalExpensesReportTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "AdditionalExpensesReport")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AdditionalExpensesReport").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetRptAdditionalExpensesResult> _rtnList = null;
                    
        //            try {
        //                if (Func.IsUnitTestCase(_t.wType))
        //                    _rtnList = GetRptAdditionalExpenses(JsonConvert.DeserializeObject<GetRptAdditionalExpensesRt>(_t.wInputJson), ref _rtnMsg).ToList();

        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptAdditionalExpensesResult), __testresultlist);

        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            } catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }

        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }

        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into qa.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //    /*
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "AdditionalExpensesReport").ToList();
        //    int iTestCaseSeqNo = 0;
        //    foreach (TestCaseModel _t in _tcl) {
        //        iTestCaseSeqNo++;
        //        string sMessage = "";
        //        DateTime dtStart = DateTime.Now;
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetRptAdditionalExpensesResult[] _rtnList = GetRptAdditionalExpenses(JsonConvert.DeserializeObject<GetRptAdditionalExpensesRt>(_t.wInputJson), ref _rtnMsg);
        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
        //            // Create a test result object to list  
        //            sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //                 TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

        //            Assert.Fail(sMessage);
        //        }

        //        if (_rtnList.Length == 0) {
        //            sMessage = "There is no result output from Stored Procedure [spq].[GetRptAdditionalExpenses] by testing input.";

        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
        //            Assert.Fail(sMessage);
        //        }

        //        //Check if key field is NULL. 
        //        //if (_rtnList[0].wBookingType == null || _rtnList[0].wRefNo == null || _rtnList[0].wPayMethod == null || _rtnList[0].wDebitAgentCode == null || _rtnList[0].wDetail == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wExpCategory == null || _rtnList[0].wTotalCost == null)
        //        //    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetRptAdditionalExpenses] is null.");
        //        sMessage = "Test case is passed";
        //        __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //                   TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //    */

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRptAdditionalExpensesResult)),
        //    //   RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRptAdditionalExpenses", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //}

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
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);
        }


        /// <summary>
        /// The original function to call report is private. Cannot be called in this class.
        /// Copied one for testing 
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetRptAdditionalExpensesResult[] GetRptAdditionalExpenses(GetRptAdditionalExpensesRt pRt, ref string pMsg) {
            GetRptAdditionalExpensesResult[] list = null;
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

            return list;
        }

    }

    /// <summary>
    /// The original class GetRptAdditionalExpensesRt is private. Cannot be called in this class.
    /// Copied one for testing 
    /// </summary>
    [DataContract]
    public sealed class GetRptAdditionalExpensesRt : RollsMary.Share.Models.BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pDebitCounter { get; set; }
        [DataMember]
        public string pRequestCounter { get; set; }
        [DataMember]
        public long? pExpenseType { get; set; }
        [DataMember]
        public DateTime pFDate { get; set; }
        [DataMember]
        public DateTime pTDate { get; set; }
        [DataMember]
        public string pLangCode { get; set; }
    }

}