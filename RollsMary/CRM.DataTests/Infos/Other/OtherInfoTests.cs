using CRM.Data.DataContext.OtherDataContext;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.Other.Tests {
    [TestFixture()]
    public class CRM_OtherInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OtherInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            //if (__testCaseList == null)
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Other", "CRM");

            if (__info == null)
                __info = new OtherInfo();
        }

        [Test()]
        public void GetCasinoCardTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCasinoCardResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCasinoCard", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetCasinoCardTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAgentFollowUpTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentFollowUpResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentFollowUp", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentFollowUpDtlTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentFollowUpDtlResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentFollowUpDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentFollowUpTeamMemberListTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentFollowUpTeamMemberListResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentFollowUpTeamMemberList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetAgentFollowUpTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetAgentFollowUpDtlTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}       

        [Test()]
        public void GetComplaintLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetComplaintTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaint", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetComplaintFollowTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintFollowResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintFollow", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetComplaintFollowLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintFollowLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintFollowLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetComplaintUserLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintUserLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintUserLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetComplaintTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetComplaintFollowTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAdviceLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdviceLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdviceLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAdviceTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdviceResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdvice", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetAdviceTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetPointsTradingLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPointsTradingTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTrading", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetPointsTradingTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetPointsTradingRemarksTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingRemarksResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingRemarks", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPointsTradingRemarksLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingRemarksLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingRemarksLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPointsTradingHistoryTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingHistoryResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingHistory", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPointsTradingHistoryLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingHistoryLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingHistoryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetPointsTradingRemarksTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetPointsTradingHistoryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetProcessLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetProcessLst_OtherResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetProcessLst_Other", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }
    }
}