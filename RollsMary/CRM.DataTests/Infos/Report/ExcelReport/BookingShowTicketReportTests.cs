using CRM.Data.DataContext.ReportDataContext;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport.Tests {
    [TestFixture()]
    public class CRM_BookingShowTicketReportTests {
        private List<TestCaseModel> __testCaseList = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            //if (__testCaseList == null)
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Other", "CRM");            
        }

        [Test()]
        public void BookingShowTicketReportTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRptBookingShowTicketResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRptBookingShowTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }
    }
}