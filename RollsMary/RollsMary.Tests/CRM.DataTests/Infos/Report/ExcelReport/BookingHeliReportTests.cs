using NUnit.Framework;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using CRM.Data.DataContext.ReportDataContext;
using System.Diagnostics;
using System.Runtime.Serialization;
using Newtonsoft.Json;
using CRM.Data.Helpers;


namespace CRM.Data.Infos.Report.ExcelReport.Tests {
    [TestFixture()]
    public class BookingHeliReportTests {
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


        /// <summary>
        /// Updated by Robbie. 
        /// As the sp [spq].[GetRptBookingHeli] is using temp table, the function GetStoredProcedureResultListStructure cannot get the output model.
        /// Changed to call the sp once to test.
        //[Test()]
        //public void BookingHeliReportTest() {
            
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "BookingHeliReport").ToList();
        //    int iTestCaseSeqNo = 0;
        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        iTestCaseSeqNo++;
        //        string sMessage = "";
        //        DateTime dtStart = DateTime.Now;
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetRptBookingHeliResult[] _rtnList = GetRptBookingHeli(JsonConvert.DeserializeObject<GetRptBookingHeliRt>(_t.wInputJson), ref _rtnMsg);
        //        if (_rtnMsg.ToUpper() != "" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //        {
        //            // Create a test result object to list  
        //            sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //                 TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

        //            Assert.Fail(sMessage);
        //        }

        //        if (_rtnList.Length == 0)
        //        {
        //            sMessage = "There is no result output from Stored Procedure [spq].[GetRptBookingHeli] by testing input.";

        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
        //            Assert.Fail(sMessage);
        //        }
               
        //        //Check if key field is NULL.
        //        if (_rtnList[0].wBookingType == null || _rtnList[0].wRefNo == null || _rtnList[0].wPayMethod == null || _rtnList[0].wDebitAgentCode == null || _rtnList[0].wDetail == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wExpCategory == null || _rtnList[0].wTotalCost == null)
        //        {
        //            sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRptBookingHeli] is null";

        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
        //            Assert.Fail(sMessage);
        //        }

        //        sMessage = "Test case is passed";
        //        __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //                   TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
        //    }
        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        /// <summary>
        /// This function will run after a test is finished. One test one call.
        /// </summary>
        [NUnit.Framework.TearDown]
        public void AfterEachTest()
        {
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
        public void AfterAllTest()
        {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);
        }


        /// <summary>
        /// The original function to call report and class GetRptBookingHeli are private. Cannot be called in this class.
        /// Copied one for testing 
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        GetRptBookingHeliResult[] GetRptBookingHeli(GetRptBookingHeliRt pRt, ref string pMsg)
        {
            GetRptBookingHeliResult[] list = null;
            try
            {
                using (var dc = this.ReportDataContext)
                {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingHeli(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            }
            catch (Exception e)
            {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingHeli", e);
            }

            return list;
        }

        /// <summary>
        /// The original GetRptBookingHeliRt is private and cannot be called.
        /// Copied on for unit test
        /// </summary>
        [DataContract]
        class GetRptBookingHeliRt : RollsMary.Share.Models.BaseRt
        {
            [DataMember]
            public string pAgentCodeIn { get; set; }
            [DataMember]
            public string pDebitCounter { get; set; }
            [DataMember]
            public string pRequestCounter { get; set; }
            [DataMember]
            public string pSupplier { get; set; }
            [DataMember]
            public long? pRouteRid { get; set; }
            [DataMember]
            public DateTime pFDate { get; set; }
            [DataMember]
            public DateTime pTDate { get; set; }
            [DataMember]
            public string pLangCode { get; set; }
        }

    }

}