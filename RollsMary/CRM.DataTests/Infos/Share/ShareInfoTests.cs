using CRM.Data.DataContext.ShareContext;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.Share.Tests {
    [TestFixture()]
    public class CRM_ShareInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private ShareInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            //if (__testCaseList == null)
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Share", "CRM");

            if (__info == null)
                __info = new ShareInfo();
        }

        [Test()]
        public void GetTaskSheetLst_BaseTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetLst_BaseResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetLst_Base", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetTaskSheetTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheet", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetTaskSheetTypeLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetTypeLst_ShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetTypeLst_Share", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetTaskSheetTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentInfo_CustResult)),
        //      RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentInfo_Cust", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetTaskSheetTypeTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetTypeLst_ShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetTypeLst_Share", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentAuthList_ByAgentCodeTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthList_ByAgentCodeInResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthList_ByAgentCodeIn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentAuthListsTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthListsResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthLists", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentAuthList_ByCNameTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthList_ByCNameResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthList_ByCName", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentAuthListDtl_ByAgentCodeInTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthListDtl_ByAgentCodeInResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthListDtl_ByAgentCodeIn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetUsers_ByDeptTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUsers_ByDeptResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUsers_ByDept", "ROLLSMARY"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetDeptFollowUserTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptFollowUserResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptFollowUser", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetHotelTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotel_ShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotel_Share", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetHotelRoomTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRoomResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRoom", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetRoomAllotmentTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotment", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetExpenseTypeTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetExpenseType_ShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetExpenseType_Share", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetExpenseSubtypeTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetExpenseSubtypeResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetExpenseSubtype", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetRouteTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoute_ShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoute_Share", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPersonTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPerson", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPersonAuthTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonAuthResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonAuth", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPersonListTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonListResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPersonTravelDocTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonTravelDocResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonTravelDoc", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetTicketCollectionPointTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketCollectionPointResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketCollectionPoint", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetVoucherTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVoucherResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVoucher", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetVoucherTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentInfo_CustResult)),
        //      RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentInfo_Cust", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCmpyLineGrpTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCmpyLineGrpResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCmpyLineGrp", "ROLLSMARY"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetShowTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShowResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShow", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetTravelPackageListTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelPackageListResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelPackageList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetSMSHistoryTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSMSHistoryResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSMSHistory", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetSMSTemplateByPrefixTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSMSTemplateByPrefixResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSMSTemplateByPrefix", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetSpaListTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSpaListResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSpaList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetEventCodeListTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetEventCodeListResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetEventCodeList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetDocumentByRefTableTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDocumentByRefTable_ShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDocumentByRefTable_Share", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetTravelAgencyListForShareTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyListForShareResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgencyListForShare", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCompByUserTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCompByUserResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCompByUser", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetUnqualifiedLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUnqualifiedLstResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUnqualifiedLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetUnqualifiedTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUnqualifiedResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUnqualified", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetUnqualifiedTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentInfo_CustResult)),
        //      RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentInfo_Cust", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCustomQueryTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQuery", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCustomQueryLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryLstResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetCustomQueryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentInfo_CustResult)),
        //      RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentInfo_Cust", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCustomQueryColumnTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryColumnResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryColumn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCustomQueryColumnLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryColumnLstResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryColumnLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetCustomQueryColumnTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentInfo_CustResult)),
        //      RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentInfo_Cust", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCustomQueryFilterTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryFilterResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryFilter", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCustomQueryFilterLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryFilterLstResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryFilterLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetCustomQueryFilterTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentInfo_CustResult)),
        //      RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentInfo_Cust", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCustomQueryLstByTargetGroupTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryLstByTargetGroupResult)),
              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryLstByTargetGroup", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }
    }
}