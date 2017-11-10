using CRM.Data.DataContext.MasterDataContext;
using CRM.Data.RequestModels.Master;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace CRM.Data.Infos.Master.Tests {
    [TestFixture()]
    public class MasterInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private MasterInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Master", "CRM");

            if (__info == null)
                __info = new MasterInfo();
        }

        [Test()]
        public void GetDepartmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDepartment").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDepartmentResult> _rtnList = __info.GetDepartment(ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDepartmentResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDepartment", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetNonTeamMemberListTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNonTeamMemberList").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetNonTeamMemberListResult> _rtnList = __info.GetNonTeamMemberList(JsonConvert.DeserializeObject<GetNonTeamMemberListRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetNonTeamMemberListResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetNonTeamMemberList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetTeamMemberListTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTeamMemberList").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetTeamMemberListResult> _rtnList = __info.GetTeamMemberList(JsonConvert.DeserializeObject<GetTeamMemberListRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamMemberListResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamMemberList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetTeamTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetTeamMemberTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetPassportIssuedCountryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}       

        //[Test()]
        //public void SetParentChildTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void GetLookupByLangCdTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookupByLangCd").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetLookupByLangCdResult> _rtnList = __info.GetLookupByLangCd(JsonConvert.DeserializeObject<GetCounterRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetLookupByLangCdResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetLookupByLangCd", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetLookUpTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookUp").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLookUpResult> _rtnList = __info.GetLookUp(JsonConvert.DeserializeObject<GetLookUpRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetLookUpResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetLookUp", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetLookUpTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetLookupTypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookupType").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLookupTypeResult> _rtnList = __info.GetLookupType(ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetLookupTypeResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetLookupType", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetExpenseTypeTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetServiceCounterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCounter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetServiceCounterResult> _rtnList = __info.GetServiceCounter(JsonConvert.DeserializeObject<GetServiceCounterRt>(_t.wInputJson), "zh-TW", ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetServiceCounterResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetServiceCounter", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetServiceCounterTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetServiceCounterContactTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCounterContact").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetServiceCounterContactResult> _rtnList = __info.GetServiceCounterContact(JsonConvert.DeserializeObject<GetServiceCounterContactRt>(_t.wInputJson), "zh-TW", ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetServiceCounterContactResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetServiceCounterContact", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionServiceCounterTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ToXMLForStrCounterTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetRouteTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void GetDepartmentTeamTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDepartmentTeam").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetDepartmentTeamResult> _rtnList = __info.GetDepartmentTeam(JsonConvert.DeserializeObject<GetDepartmentTeamRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDepartmentTeamResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDepartmentTeam", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetDepartmentTeamTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetTravelAgencyTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgency").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelAgencyResult> _rtnList = __info.GetTravelAgency(JsonConvert.DeserializeObject<GetTravelAgencyRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgency", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetTravelAgencyTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetTicketCollectionPointTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetPersonTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetPersonTravelDocTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetExpenseSubtypeTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void GetRouteTicketTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRouteTicket").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetRouteTicketResult> _rtnList = __info.GetRouteTicket(JsonConvert.DeserializeObject<GetRouteTicketRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRouteTicketResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRouteTicket", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetRouteTicketTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAirportTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirport").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirportResult> _rtnList = __info.GetAirport(JsonConvert.DeserializeObject<GetAirportRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirportResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirport", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetAirportTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ActionClientSettingsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ToXMLForClientSettingsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetShowDetailsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetShowTicketPriceTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetSpaDetailTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpaDetail").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSpaDetailResult> _rtnList = __info.GetSpaDetail(JsonConvert.DeserializeObject<GetSpaDetailRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSpaDetailResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSpaDetail", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetSpaDetailTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetShiftDetailsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShiftDetails").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShiftDetails_MasterResult> _rtnList = __info.GetShiftDetails(JsonConvert.DeserializeObject<GetShiftDetailsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShiftDetails_MasterResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShiftDetails", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetShiftDetailsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetTaskSheetTypeLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetTypeLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTaskSheetTypeLstResult> _rtnList = __info.GetTaskSheetTypeLst(JsonConvert.DeserializeObject<GetTaskSheetTypeLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetTypeLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetTypeLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTaskSheetTypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetType").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTaskSheetTypeResult> _rtnList = __info.GetTaskSheetType(JsonConvert.DeserializeObject<GetTaskSheetTypeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetTypeResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetType", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetTaskSheetTypeTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetShiftHandoverTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShiftHandover").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShiftHandoverResult> _rtnList = __info.GetShiftHandover(JsonConvert.DeserializeObject<GetShiftHandoverRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShiftHandoverResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShiftHandover", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetShiftPeriodByDepartmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShiftPeriodByDepartment").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShiftPeriodByDepartmentResult> _rtnList = __info.GetShiftPeriodByDepartment(JsonConvert.DeserializeObject<GetShiftPeriodByDepartmentRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShiftPeriodByDepartmentResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShiftPeriodByDepartment", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetShiftHandoverDetailsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetRestaurantSettingTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ActionAllotmentHotelTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetHotelTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetHotelRoomTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetHotelRoomPricingTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetHotelRoomPricingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRoomPricing").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRoomPricingResult> _rtnList = __info.GetHotelRoomPricing(JsonConvert.DeserializeObject<GetHotelRoomPricingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRoomPricingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRoomPricing", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionRoomAllotmentTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ToXMLTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAllotmentHotelDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentHotelDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentHotelDtlResult> _rtnList = __info.GetAllotmentHotelDtl(JsonConvert.DeserializeObject<GetAllotmentHotelDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentHotelDtlResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentHotelDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAllotmentHotelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentHotel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentHotelResult> _rtnList = __info.GetAllotmentHotel(JsonConvert.DeserializeObject<GetAllotmentHotelRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentHotelResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentHotel", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ToXMLForAllotmentHotelTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetShowTicketPriceByShowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShowTicketPriceByShowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShowTicketPriceByShowIDResult> _rtnList = __info.GetShowTicketPriceByShowID(JsonConvert.DeserializeObject<GetShowTicketPriceByShowIDRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShowTicketPriceByShowIDResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShowTicketPriceByShowID", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPersonMemberCardTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonMemberCard").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonMemberCardResult> _rtnList = __info.GetPersonMemberCard(JsonConvert.DeserializeObject<GetPersonMemberCardRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonMemberCardResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonMemberCard", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPersonPreferenceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonPreference").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonPreferenceResult> _rtnList = __info.GetPersonPreference(JsonConvert.DeserializeObject<GetPersonPreferenceRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonPreferenceResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonPreference", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPersonRelationshipTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonRelationship").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonRelationshipResult> _rtnList = __info.GetPersonRelationship(JsonConvert.DeserializeObject<GetPersonRelationshipRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonRelationshipResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonRelationship", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetPreferenceTypeTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPreferenceType").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetPreferenceTypeResult> _rtnList = __info.GetPreferenceType(JsonConvert.DeserializeObject<GetPreferenceTypeRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPreferenceTypeResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPreferenceType", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetPreferenceSubtypeTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPreferenceSubtype").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetPreferenceSubtypeResult> _rtnList = __info.GetPreferenceSubtype(JsonConvert.DeserializeObject<GetPreferenceSubtypeRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPreferenceSubtypeResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPreferenceSubtype", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetRoomAllotmentServiceCounterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotmentServiceCounter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomAllotmentServiceCounterResult> _rtnList = __info.GetRoomAllotmentServiceCounter(JsonConvert.DeserializeObject<GetRoomAllotmentServiceCounterRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentServiceCounterResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotmentServiceCounter", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetEventCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEventCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEventCodeResult> _rtnList = __info.GetEventCode(JsonConvert.DeserializeObject<GetEventCodeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetEventCodeResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetEventCode", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetEventCodeTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetTaskSheetLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTaskSheetLstResult> _rtnList = __info.GetTaskSheetLst(JsonConvert.DeserializeObject<GetWorkLogRt>(_t.wInputJson), out _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPersonAuthByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonAuthByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonAuthByAgentCodeInResult> _rtnList = __info.GetPersonAuthByAgentCodeIn(JsonConvert.DeserializeObject<GetPersonAuthByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonAuthByAgentCodeInResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonAuthByAgentCodeIn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCounterLogSheetTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterLogSheet").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterLogSheetResult> _rtnList = __info.GetCounterLogSheet(JsonConvert.DeserializeObject<GetServiceCounterLogLstRt>(_t.wInputJson), "zh-TW", ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCounterLogSheetResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCounterLogSheet", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCounterLogLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterLogLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterLogLstResult> _rtnList = __info.GetCounterLogLst(JsonConvert.DeserializeObject<GetServiceCounterLogDtRt>(_t.wInputJson), "zh-TW", ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCounterLogLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCounterLogLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetCounterLogTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetChild_ByParentRIDResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetChild_ByParentRID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}
    }
}