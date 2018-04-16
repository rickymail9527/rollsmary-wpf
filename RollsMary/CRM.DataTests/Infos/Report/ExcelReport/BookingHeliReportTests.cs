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
        private List<TestCaseModel> __testCaseList = null;
        private string crmConnectionString = CRM.DataTests.Properties.Settings.Default.CRMConnectionString;
        ReportDataContext ReportDataContext;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Booking", "CRM");
            ReportDataContext = new ReportDataContext(crmConnectionString);
        }


        /// <summary>
        /// Updated by Robbie. 
        /// As the sp [spq].[GetRptBookingHeli] is using temp table, the function GetStoredProcedureResultListStructure cannot get the output model.
        /// Changed to call the sp once to test.
        [Test()]
        public void BookingHeliReportTest() {
            

            //GetRptBookingHeli
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "BookingHeliReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetRptBookingHeliResult[] _rtnList = GetRptBookingHeli(JsonConvert.DeserializeObject<GetRptBookingHeliRt>(_t.wInputJson), ref _rtnMsg);
                if (_rtnMsg.ToUpper() != "" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Length == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetRptBookingHeli] by testing input.");

                //Check if key field is NULL.
                if (_rtnList[0].wBookingType == null || _rtnList[0].wRefNo == null || _rtnList[0].wPayMethod == null || _rtnList[0].wDebitAgentCode == null || _rtnList[0].wDetail == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wExpCategory == null || _rtnList[0].wTotalCost == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetRptBookingHeli].");

            }

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");



        }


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