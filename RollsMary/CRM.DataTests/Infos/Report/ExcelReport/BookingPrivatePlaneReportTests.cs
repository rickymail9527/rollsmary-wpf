using NUnit.Framework;
using CRM.Data.Infos.Report.ExcelReport;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.UnitTest.Models;
using RollsMary.UnitTest;
using CRM.Data.DataContext.ReportDataContext;

namespace CRM.Data.Infos.Report.ExcelReport.Tests {
    [TestFixture()]
    public class CRM_BookingPrivatePlaneReportTests {
        private List<TestCaseModel> __testCaseList = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            //if (__testCaseList == null)
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Other", "CRM");            
        }

        [Test()]
        public void BookingPrivatePlaneReportTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRptBookingPrivatePlaneResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRptBookingPrivatePlane", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }
    }
}