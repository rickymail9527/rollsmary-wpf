using CRM.Data.DataContext.OtherDataContext;
using CRM.Data.RequestModels.Other;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace CRM.Data.Infos.Other.Tests {
    [TestFixture()]
    public class OtherInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OtherInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Other", "CRM");

            if (__info == null)
                __info = new OtherInfo();
        }

        //[Test()]
        //public void GetCasinoCardTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCasinoCard").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetCasinoCardResult> _rtnList = __info.GetCasinoCard(JsonConvert.DeserializeObject<GetCasinoCardRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCasinoCardResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCasinoCard", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetCasinoCardTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTeamListResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTeamList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void GetAgentFollowUpTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollowUp").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAgentFollowUpResult> _rtnList = __info.GetAgentFollowUp(JsonConvert.DeserializeObject<GetAgentFollowUpRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentFollowUpResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentFollowUp", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentFollowUpDtlTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollowUpDtl").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAgentFollowUpDtlResult> _rtnList = __info.GetAgentFollowUpDtl(JsonConvert.DeserializeObject<GetAgentFollowUpDtlRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentFollowUpDtlResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentFollowUpDtl", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentFollowUpTeamMemberListTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollowUpTeamMemberList").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAgentFollowUpTeamMemberListResult> _rtnList = __info.GetAgentFollowUpTeamMemberList(JsonConvert.DeserializeObject<GetAgentFollowUpTeamMemberListRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentFollowUpTeamMemberListResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentFollowUpTeamMemberList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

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
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetComplaintLstResult> _rtnList = __info.GetComplaintLst(JsonConvert.DeserializeObject<GetComplaintLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetComplaintTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaint").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetComplaintResult> _rtnList = __info.GetComplaint(JsonConvert.DeserializeObject<GetComplaintRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaint", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetComplaintFollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintFollow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetComplaintFollowResult> _rtnList = __info.GetComplaintFollow(JsonConvert.DeserializeObject<GetComplaintFollowRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintFollowResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintFollow", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetComplaintFollowLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintFollowLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetComplaintFollowLstResult> _rtnList = __info.GetComplaintFollowLst(JsonConvert.DeserializeObject<GetComplaintFollowLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintFollowLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintFollowLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetComplaintUserLstTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetComplaintUserLst").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetComplaintUserLstResult> _rtnList = __info.GetComplaintUserLst(JsonConvert.DeserializeObject<GetComplaintUserLstRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetComplaintUserLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetComplaintUserLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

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
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdviceLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdviceLstResult> _rtnList = __info.GetAdviceLst(JsonConvert.DeserializeObject<GetAdviceLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdviceLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdviceLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAdviceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdvice").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdviceResult> _rtnList = __info.GetAdvice(JsonConvert.DeserializeObject<GetAdviceRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdviceResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdvice", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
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
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointsTradingLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPointsTradingLstResult> _rtnList = __info.GetPointsTradingLst(JsonConvert.DeserializeObject<GetPointsTradingLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPointsTradingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointsTrading").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPointsTradingResult> _rtnList = __info.GetPointsTrading(JsonConvert.DeserializeObject<GetPointsTradingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTrading", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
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
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointsTradingRemarks").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPointsTradingRemarksResult> _rtnList = __info.GetPointsTradingRemarks(JsonConvert.DeserializeObject<GetPointsTradingRemarksRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingRemarksResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingRemarks", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPointsTradingRemarksLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointsTradingRemarksLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPointsTradingRemarksLstResult> _rtnList = __info.GetPointsTradingRemarksLst(JsonConvert.DeserializeObject<GetPointsTradingRemarksLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingRemarksLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingRemarksLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPointsTradingHistoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointsTradingHistory").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPointsTradingHistoryResult> _rtnList = __info.GetPointsTradingHistory(JsonConvert.DeserializeObject<GetPointsTradingHistoryRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingHistoryResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingHistory", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPointsTradingHistoryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPointsTradingHistoryLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPointsTradingHistoryLstResult> _rtnList = __info.GetPointsTradingHistoryLst(JsonConvert.DeserializeObject<GetPointsTradingHistoryLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPointsTradingHistoryLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPointsTradingHistoryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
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
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetProcessLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetProcessLst_OtherResult> _rtnList = __info.GetProcessLst(JsonConvert.DeserializeObject<GetProcessLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetProcessLst_OtherResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetProcessLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }
}