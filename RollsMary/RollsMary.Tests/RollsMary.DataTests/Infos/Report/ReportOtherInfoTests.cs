using NUnit.Framework;
using RollsMary.Data.Infos;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;

namespace RollsMary.DataTests.Infos.Report {
    [TestFixture()]
    public class ReportOtherInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private ReportInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");
            UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");        

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "Report");
            }

            if (__info == null)
                __info = new ReportInfo();
        }

        //[Test()]
        //public void GetRptMDWinLossInfoV2Test() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossInfoV2").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetRptMDWinLossInfoV2Rt _rt = JsonConvert.DeserializeObject<GetRptMDWinLossInfoV2Rt>(_t.wInputJson);
        //        List<GetRptMDWinLossInfoV2Result> _rtnList = __info.GetRptMDWinLossInfoV2(_rt.pAgentCodeIn, _rt.pShowSubLevel);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentRelationTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelation").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetAgentRelationRt _rt = JsonConvert.DeserializeObject<GetAgentRelationRt>(_t.wInputJson);
        //        List<GetAgentRelationResult> _rtnList = __info.GetAgentRelation(_rt.pAgentCodeIn, _rt.pOtherAgent);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentCreditV2Test() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditV2").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetAgentCreditV2Rt _rt = JsonConvert.DeserializeObject<GetAgentCreditV2Rt>(_t.wInputJson);
        //        List<GetAgentCredit_AgentCodeIn_V2Result> _rtnList = __info.GetAgentCreditV2(_rt.pAgentCodeIn);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetRptMDWinLossMthDtlTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossMthDtl").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetRptMDWinLossMthDtlRt _rt = JsonConvert.DeserializeObject<GetRptMDWinLossMthDtlRt>(_t.wInputJson);
        //        List<GetRptMDWinLossMthDtlResult> _rtnList = __info.GetRptMDWinLossMthDtl(_rt.pAgentCodeIn, _rt.pShowSubLevel, _rt.pLocation);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentCreditPreset_AgentCodeInTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditPreset_AgentCodeIn").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetAgentCreditPreset_AgentCodeInRt _rt = JsonConvert.DeserializeObject<GetAgentCreditPreset_AgentCodeInRt>(_t.wInputJson);
        //        List<GetAgentCreditPreset_AgentCodeInResult> _rtnList = __info.GetAgentCreditPreset_AgentCodeIn(_rt.pAgentCodeIn);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetRptMDLabelTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDLabel").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetRptMDLabelRt _rt = JsonConvert.DeserializeObject<GetRptMDLabelRt>(_t.wInputJson);
        //        List<GetRptMDLabelResult> _rtnList = __info.GetRptMDLabel(_rt.pAgentCodeIn);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentContactCountTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentContactCount").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetAgentContactCountRt _rt = JsonConvert.DeserializeObject<GetAgentContactCountRt>(_t.wInputJson);
        //        List<GetAgentContactCountResult> _rtnList = __info.GetAgentContactCount(_rt.pAgentCodeIn, _rt.pLang);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetAgentContactDtlTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentContactDtl").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetAgentContactDtlRt _rt = JsonConvert.DeserializeObject<GetAgentContactDtlRt>(_t.wInputJson);
        //        List<GetAgentContactDtlResult> _rtnList = __info.GetAgentContactDtl(_rt.pAgentCodeIn, _rt.pRecordCnt, _rt.pLang);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetDocumentByCategoryTypeTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByCategoryType").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        GetDocumentByCategoryTypeRt _rt = JsonConvert.DeserializeObject<GetDocumentByCategoryTypeRt>(_t.wInputJson);
        //        List<GetDocumentByCategoryTypeResult> _rtnList = __info.GetDocumentByCategoryType(_rt.pRefID, _rt.pCatgory, _rt.pType, _rt.pPageSize, _rt.pPageNum);

        //        if (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)
        //            Assert.Fail((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : "");
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}




    }
}
