using NUnit.Framework;
using CRM.Data.Infos.Report.ExcelReport;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CRM.Data.DataContext.ReportDataContext;
using RollsMary.UnitTest.Models;
using RollsMary.UnitTest;
using System.Diagnostics;
using System.Runtime.Serialization;
using Newtonsoft.Json;
using CRM.Data.Helpers;

namespace CRM.Data.Infos.Report.ExcelReport.Tests {
    [TestFixture()]
    public class BookingAirTicketReportTests {
        private List<TestCaseModel> __testCaseList = null;

        private string crmConnectionString = CRM.DataTests.Properties.Settings.Default.CRMConnectionString;
        ReportDataContext ReportDataContext;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Booking", "CRM");
            ReportDataContext = new ReportDataContext(crmConnectionString);

            //if (__testCaseList == null)
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Other", "CRM");            
        }

        /// <summary>
        /// Updated by Robbie. 
        /// As the sp [spq].[GetRptBookingAirTicket] is using temp table, the function GetStoredProcedureResultListStructure cannot get the output model.
        /// Changed to call the sp once to test.
        /// </summary>
        [Test()]
        public void BookingAirTicketReportTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "BookingAirTicketReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetRptBookingAirTicketResult[] _rtnList = GetRptBookingAirTicket(JsonConvert.DeserializeObject<GetRptBookingAirTicketRt>(_t.wInputJson), ref _rtnMsg);
                if (_rtnMsg.ToUpper() != "" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Length == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetRptBookingAirTicket]  by testing input..");

                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingType == null || _rtnList[0].wRefNo == null || _rtnList[0].wPayMethod == null || _rtnList[0].wDebitAgentCode == null || _rtnList[0].wDetail == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wExpCategory == null || _rtnList[0].wTotalCost == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetRptBookingAirTicket].");

            }

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }


        /// <summary>
        /// Created by : Robbie
        /// Class ExcelReport is private. Cannot call ExcelReport.GetRptBookingAirTicket in this level
        /// For no editing the original one, I copied one.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        GetRptBookingAirTicketResult[] GetRptBookingAirTicket(GetRptBookingAirTicketRt pRt, ref string pMsg)
        {
            GetRptBookingAirTicketResult[] list = null;
            try
            {

                using (var dc = this.ReportDataContext)
                {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingAirTicket(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            }
            catch (Exception e)
            {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingAirTicket", e);
            }

            return list;
        }



    }


    /// <summary>
    /// Created by : Robbie
    /// The original one in CRM.Data.RequestModels.Report is private. Cannot use input model GetRptBookingAirTicketRt
    /// For no editing the original one, I copied one.
    /// 
    /// </summary>
    /// 
    [DataContract]
    class GetRptBookingAirTicketRt : RollsMary.Share.Models.BaseRt
    {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pDebitCounter { get; set; }
        [DataMember]
        public string pRequestCounter { get; set; }
        [DataMember]
        public long? pSupplierRid { get; set; }
        [DataMember]
        public DateTime pFDate { get; set; }
        [DataMember]
        public DateTime pTDate { get; set; }
        [DataMember]
        public string pLangCode { get; set; }
    }
}
