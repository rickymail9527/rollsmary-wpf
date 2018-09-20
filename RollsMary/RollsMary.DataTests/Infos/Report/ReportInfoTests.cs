using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share.Helper;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.Data.Infos.Tests
{
    [TestFixture()]
    public class ReportInfoTests
    {

        private List<TestCaseModel> __testCaseList = null;
        private ReportInfo __info = null;

        [TestFixtureSetUp]
        public void Setup()
        {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null)
            {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "Report");
            }

            if (__info == null)
                __info = new ReportInfo();
        }


        [Test()]
        public void GetMthEndInfo_SHRTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndInfo_SHR").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<spqGetMthEndInfo_SHRResult> _rtnList = __info.GetMthEndInfo_SHR(rt.pCompNo, rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pTranType, rt.pIsSummary, rt.pCreateRec, rt.pLocationGrp, rt.pTryRunMode, rt.pUpdBy).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndInfo_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndInfo_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndInfo_ReportResult> _rtnList = __info.GetMthEndInfo_Report(rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pTryRunMode, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleItemSetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleItemSet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleItemSetResult> _rtnList = __info.GetSettleItemSet((int)rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pRollTypeCode, rt.pType, rt.pStatus, rt.pAgentCodeIn, rt.pAgentSrcMode, rt.pAgentCName, rt.pAgentEName, rt.pTel, rt.pLang, rt.pOpenFrDate, rt.pOpenToDate, rt.pCommRate, rt.pDrinkRate, rt.pRollingOnly, rt.pUserLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOperateCapitalByMonthlyTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateCapitalByMonthly").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOperateCapitalByMonthlyResult> _rtnList = __info.GetRptOperateCapitalByMonthly(rt.pAgentCodeIn, rt.pYearMth, rt.pFDate, rt.pTDate, rt.pIsSummary, rt.pIntrolduceMode, rt.pOperatecompRID).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOperateCapitalByMonthlyTableTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateCapitalByMonthlyTable").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                DataTable _rtnList = __info.GetRptOperateCapitalByMonthlyTable(rt.pAgentCodeIn, rt.pYearMth, rt.pFDate, rt.pTDate, rt.pIsSummary, rt.pIntrolduceMode, rt.pOperatecompRID);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_GetValue_RptOpeCapitalByMonthlyTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void OP_GetSettlePeriodByYearMthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetSettlePeriodByYearMth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<OP_GetSettlePeriodByYearMthResult> _rtnList = __info.OP_GetSettlePeriodByYearMth(rt.pYearMth, ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptBPlayConfirmSheetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBPlayConfirmSheet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBPlayConfirmSheetResult> _rtnList = __info.GetRptBPlayConfirmSheet(rt.pRefNo).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptBPlayWinLossCustTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBPlayWinLossCust").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBPlayWinLossCustResult> _rtnList = __info.GetRptBPlayWinLossCust(rt.pCompNo, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss, rt.pShowType, rt.pIntroduceMode, rt.pBPlayCompRID, rt.pShowCustWinLoss, rt.pIsCompSummary, rt.pRollTranYearMth, rt.pLineGrp, rt.pShowEasyBetBOnly).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptChipTran2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptChipTran2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptChipTran2Result> _rtnList = __info.GetRptChipTran2(rt.pType, (int)rt.pCompNo, rt.pFAgentCode, rt.pTAgentCode, rt.pFDate, rt.pTDate, rt.pIBType, rt.pLineGrp, rt.pIsInternal, rt.pLocation, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptChipTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptChipTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptChipTranResult> _rtnList = __info.GetRptChipTran(rt.pLineGrp, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pType, rt.pFDate, rt.pTDate).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptChipTranSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptChipTranSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptChipTranSumResult> _rtnList = __info.GetRptChipTranSum((int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn, rt.pTDate, rt.pIBType, rt.pLineGrp, rt.pDayIssueInterest, rt.pIsInternal, rt.pSubAgentChecked, rt.pHaveInterestAcctOnly, rt.pCustomerRid, rt.pLocation, rt.pLocationGrp, rt.pIsShowComp_F).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCounterBalAuditTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCounterBalAudit").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCounterBalAuditResult> _rtnList = __info.GetRptCounterBalAudit(rt.pLineGrp, rt.pDate, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCounterBalTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCounterBal").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCounterBalResult> _rtnList = __info.GetRptCounterBal(rt.pCompanies, rt.pCageCodeIn, (DateTime)rt.pDate, rt.pLineGrp, rt.pIsAllLine, rt.pIsViewAll).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFBPlayConfirmSheetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFBPlayConfirmSheet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFBPlayConfirmSheetResult> _rtnList = __info.GetRptFBPlayConfirmSheet(rt.pRefNo).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptForeignWinLossCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptForeignWinLossComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptForeignWinLossCompResult> _rtnList = __info.GetRptForeignWinLossComp(rt.pType, rt.pForeignCompRID, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptForeignWinLossCustTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptForeignWinLossCust").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptForeignWinLossCustResult> _rtnList = __info.GetRptForeignWinLossCust(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss, rt.pShowType, rt.pIntroduceMode, rt.pForeignCompRID, rt.pShowCustWinLoss, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptHotelRoomReservedTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptHotelRoomReserved").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptHotelRoomReservedResult> _rtnList = __info.GetRptHotelRoomReserved((int)rt.pCompNo, Convert.ToDateTime(rt.pDate)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptIOUTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptIOUTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptIOUTranResult> _rtnList = __info.GetRptIOUTran(rt.pType, (int)rt.pCompNo, rt.pCompanies, rt.pFAgentCode, rt.pTAgentCode, rt.pFDate, rt.pTDate, rt.pIOUType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptJ11J12Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptJ11J12").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptJ11J12Result> _rtnList = __info.GetRptJ11J12(rt.pDatePeroid, (int)rt.pCompNo, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMonthlyInterestTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMonthlyInterest").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMonthlyInterestResult> _rtnList = __info.GetRptMonthlyInterest((int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn, rt.pLineGrp, rt.pFIntDate, rt.pTIntDate, rt.pFUpdtDate, rt.pTUpdtDate, rt.pLocation, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOperateExternalListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateExternal").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOperateExternalResult> _rtnList = __info.GetRptOperateExternalList(rt.pFromDate, rt.pToDate, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOperateWinLossCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateWinLossComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOperateWinLossCompResult> _rtnList = __info.GetRptOperateWinLossComp(rt.pType, rt.pOperateCompRID, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOperateWinLossCompTableTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateWinLossCompTable").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOperateWinLossCompResult> _rtnList = __info.GetRptOperateWinLossCompTable(rt.pCurrCodeType, rt.pType, rt.pOperateCompRID, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_GetValue_RptOpeWinLossCompTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRptOperateWinLossCustTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateWinLossCust").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOperateWinLossCustResult> _rtnList = __info.GetRptOperateWinLossCust(rt.pCurrCodeType, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss,
                                                      rt.pShowType, rt.pIntroduceMode, rt.pOperateCompRID).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_GetValue_RptOpeWinLossCustTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRptRoveTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRove").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRoveResult> _rtnList = __info.GetRptRove((DateTime)rt.pDate, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pCustomerRidLong).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptSettleInstantLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptSettleInstantLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptSettleInstantLstResult> _rtnList = __info.GetRptSettleInstantLst((int)rt.pCompNo, rt.pCompanies, rt.pAgentCodeIn, rt.pLineGrp, rt.pYrMth, rt.pShiftDate, rt.pShift, rt.pFDate, rt.pTDate, rt.pInstantCardCodeIn, rt.pSettleType,
                        rt.pEliteMember).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptSMSTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptSMSType").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptSMSTypeResult> _rtnList = __info.GetRptSMSType(rt.pTel, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptSuggestTranStatisticsTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptSuggestTranStatistics").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptSuggestTranStatisticsResult> _rtnList = __info.GetRptSuggestTranStatistics(rt.pFromYear, rt.pFromMth, rt.pToYear, rt.pToMth, rt.pType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSpecialMarkerListTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptSpecialMarkerLst").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptSpecialMarkerLstResult> _rtnList = __info.GetSpecialMarkerList(rt.pAgentCodeIn, rt.pCompanies, rt.pCages, rt.pRefNo, rt.pShowSubLevel, rt.pLineGrp, rt.pShowOverDueOnly,
            //                               rt.pCutOffDate, rt.pShowLineGrp, rt.pIncludeOthLineGrp, rt.pType, rt.pLang, rt.pShowByCurrCode).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetSpecialMarkerReportTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpecialMarkerReport").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptSpecialMarkerResult> _rtnList = __info.GetSpecialMarkerReport(rt.pAgentCodeIn, rt.pIOUType, rt.pTranType, rt.pShowSubLevel, rt.pCompanies, rt.pCages, rt.pRefNo, rt.pDate,
            //            rt.pShift, rt.pLineGrp, rt.pShowLevel, rt.pShowOverDueOnly, rt.pShowLineGrp, rt.pIncludeOthLineGrp, rt.pOverDueDays, rt.pType,
            //            rt.pFromDate, rt.pToDate, rt.pShowNonSettle, rt.pOperateRefNo, rt.pForeignTourNo, rt.pLang).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetSpecialMarkerTranTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpecialMarkerTran").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptSpecialMarkerTranResult> _rtnList = __info.GetSpecialMarkerTran(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pCompanies, rt.pCages, rt.pFDate, rt.pTDate, rt.pIOUGroup,
            //                                                rt.pRefNo, rt.pLineGrp, rt.pType, rt.pLang).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail("Fail");
        }

        [Test()]
        public void GetRptBusinessRollingHeaderTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBusinessRollingHeader").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBusinessRollingHeaderResult> _rtnList = __info.GetRptBusinessRollingHeader(rt.pAgentCodeIn, rt.pLocationGrp, rt.pCurrCode, rt.pCompanies, rt.pMthAddition, rt.pYearMth, rt.pVIP, rt.pGolden,
                                                            rt.pNormal, rt.pHolder, rt.pRollingOperate, rt.pRollingForeign, rt.pMarketLevelType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptBusinessRollingSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBusinessRollingSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBusinessRollingSumResult> _rtnList = __info.GetRptBusinessRollingSum(rt.pAgentCodeIn, rt.pLocationGrp, rt.pCurrCode, rt.pCompanies, rt.pCages, rt.pMthAddition, rt.pYearMth, rt.pVIP, rt.pGolden,
                                                            rt.pNormal, rt.pHolder, rt.pRollingOperate, rt.pRollingForeign, rt.pMarketLevelType, rt.pRtnCur).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTopVIPRollTreeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptTopVIPRollTree").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptTopVIPRollTreeResult> _rtnList = __info.GetTopVIPRollTree((int)rt.pCompNo, rt.pCageCodeIn, rt.pLineGrp, rt.pAgentCode, rt.pVIP, rt.pVVIP, rt.pHolder, rt.pGolden, rt.pNormal).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPInOutTimeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPInOutTime").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptVIPInOutTimeResult> _rtnList = __info.GetVIPInOutTime(rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pCompNo.GetValueOrDefault()).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetVIPUsageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPUsage").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptVIPUsageResult> _rtnList = __info.GetVIPUsage((int)rt.pCompNo, rt.pFromDate, rt.pToDate, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetChipCapitalTranByTypeTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipCapitalTranByType").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptChipCapitalTranByTypeResult> _rtnList = __info.GetChipCapitalTranByType(rt.pAgentCodeIn, rt.pTranType, rt.pType, rt.pLineGrp, rt.pFromDate,
            //rt.pToDate, (int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCName, rt.pCustCName, rt.pStatus, rt.pReportType, (int)rt.pCustomerRid, rt.pLocation, rt.pLocationGrp, rt.pIsInternal, rt.pDepositor, rt.pIsInternalUse).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetVwExpTranByAgentCageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpTranByAgentCage").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetExpTranByAgentCageResult> _rtnList = __info.GetVwExpTranByAgentCage(rt.pAgentCodeIn, rt.pCageCodeIn, rt.pCardCodeIn, rt.pExpGroup, rt.pExpType,
                                                                    rt.pYearMth, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetWinLossTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCustWinLoss").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCustWinLossResult> _rtnList = __info.GetWinLoss(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCode, rt.pFDate, rt.pTDate, rt.pAmt, rt.pLineGrp, rt.pIncludeOthLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCounterRollInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterRollInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterRollInfoResult> _rtnList = __info.GetCounterRollInfo((int)rt.pCompNo, rt.pCageCodeIn, (DateTime)rt.pDate, rt.pShift, rt.pLineGrp, rt.pGroupByCardCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCounterBalRollInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCounterBalRollInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCounterBalRollInfoResult> _rtnList = __info.GetRptCounterBalRollInfo(rt.pCompanies, rt.pCageCodeIn, (DateTime)rt.pDate, rt.pLineGrp, rt.pIsAllLine, rt.pIsViewAll).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptDetail").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndResult> _rtnList = __info.GetMthEndRptDetail(rt.pCompNo, rt.pCageCodeIn, rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode, rt.pLocationGrp, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVwIOUTranByCageByFilterTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVwIOUTranByCageByFilter").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptIOUTranByCageByFilterResult> _rtnList = __info.GetVwIOUTranByCageByFilter(rt.pAllLevelAgentCodeIn, rt.pStatus, rt.pFDate, rt.pTDate, (int)rt.pCompNo, rt.pRefNo, rt.pLineGrp, rt.pIOUType, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelRoomDetailsByRowIdTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRoomDetailsByRowId").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRoomDetailsByRowIdResult> _rtnList = __info.GetHotelRoomDetailsByRowId((int)rt.pRowId).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCountryForReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCountryForReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCountryForReportResult> _rtnList = __info.GetCountryForReport(rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCountryListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCountryList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCountryListResult> _rtnList = __info.GetCountryList().ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptUsrByIdTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptUsrById").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMUsrByIdResult> _rtnList = __info.GetRptUsrById(rt.pUsrID).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptComplexTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptComplex").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndRpt_ComplexResult> _rtnList = __info.GetMthEndRptComplex(rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pTryRunMode, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptDetailComplexTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptDetailComplex").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndRpt_V2Result> _rtnList = __info.GetMthEndRptDetailComplex(rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode, rt.pLocationGrp, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranDtlFxRateComplexTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlFxRateComplex").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlFxRate_ComplexResult> _rtnList = __info.GetSettleTranDtlFxRateComplex(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranDtl_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtl_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtl_ReportResult> _rtnList = __info.GetSettleTranDtl_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBFPointSummary_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBFPointSummary_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBFPointSummary_ReportResult> _rtnList = __info.GetBFPointSummary_Report(rt.pAgentCodeIn, rt.pYear, rt.pMonth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranDtlCount_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlCount_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlCount_ReportResult> _rtnList = __info.GetSettleTranDtlCount_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranSummary_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranSummary_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranSummary_ReportResult> _rtnList = __info.GetSettleTranSummary_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentByAgentCodeIn_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentByAgentCodeIn_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentByAgentCodeIn_ReportResult> _rtnList = __info.GetAgentByAgentCodeIn_Report(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndFxRateByYearMth_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndFxRateByYearMth_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndFxRateByYearMth_ReportResult> _rtnList = __info.GetMthEndFxRateByYearMth_Report(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranSumLastSixMth_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranSumLastSixMth_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranSumLastSixMth_ReportResult> _rtnList = __info.GetSettleTranSumLastSixMth_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndAgentRanking_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndAgentRanking_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndAgentRanking_ReportResult> _rtnList = __info.GetMthEndAgentRanking_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranLstByAgentAndYearMthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranLstByAgentAndYearMth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranLstByAgentAndYearMthResult> _rtnList = __info.GetSettleTranLstByAgentAndYearMth(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptHeader_ComplexDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptHeader_ComplexDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndRpt_ComplexDtlResult> _rtnList = __info.GetMthEndRptHeader_ComplexDtl(rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode,
                                                                        rt.pLocationGrp, rt.pTryRunMode, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptDetail_ComplexDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptDetail_ComplexDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndRpt_ComplexDtlResult> _rtnList = __info.GetMthEndRptDetail_ComplexDtl(rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode,
                                                                        rt.pLocationGrp, rt.pTryRunMode, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBPlayCommissionDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBPlayCommissionDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBPlayCommissionDtlResult> _rtnList = __info.GetBPlayCommissionDtl(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetEasyBetCommissionDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEasyBetCommissionDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEasyBetCommissionDtlResult> _rtnList = __info.GetEasyBetCommissionDtl(rt.pYearMth, rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetSettleTranInstantDtlSum_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranInstantDtlSum_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranInstantDtlSum_ReportResult> _rtnList = __info.GetSettleTranInstantDtlSum_Report(rt.pYearMth, rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void IsManilaLocationGrpTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "IsManilaLocationGrp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtn = __info.IsManilaLocationGrp(rt.pLocationGrp);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptExpensePromotionTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptExpensePromotion").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetRptExpensePromotion();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCreditControlLabelTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCreditControlLabel").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCreditControlLabelResult> _rtnList = __info.GetRptCreditControlLabel(rt.pAgentCodeIn, rt.pLabels, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCreditControl_SummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCreditControl_Summary").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCreditControl_SummaryResult> _rtnList = __info.GetRptCreditControl_Summary(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentTreeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTree").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTreeResult> _rtnList = __info.GetAgentTree(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentSummary_AllIOUTraceTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_AllIOUTrace").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_AllIOUTraceResult> _rtnList = __info.GetAgentSummary_AllIOUTrace(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetForeignGameSiteTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetForeignGameSite").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetForeignGameSiteResult _rtnList = __info.GetForeignGameSite(rt.RowID);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentListResult> _rtnList = __info.GetCreditControlAgentList(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentContactHistoryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentContactHistory").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentContactHistoryResult> _rtnList = __info.GetCreditControlAgentContactHistory(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentContactPersonTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentContactPerson").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentContactPersonResult> _rtnList = __info.GetCreditControlAgentContactPerson(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentIOUOutstandingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentIOUOutstanding").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentIOUOutstandingResult> _rtnList = __info.GetCreditControlAgentIOUOutstanding(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentDocumentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentDocument").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentDocumentResult> _rtnList = __info.GetCreditControlAgentDocument(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentIOUReturnTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentIOUReturn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentIOUReturnResult> _rtnList = __info.GetCreditControlAgentIOUReturn(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranDtlSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlSumResult> _rtnList = __info.GetSettleTranDtlSum(rt.pYearMth, rt.pSettleTranNo, rt.pAgentCodeIn, rt.pLocationGrp, rt.pLineGrp, rt.pTryRun, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptForeignRolling_V2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptForeignRolling_V2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndRptForeignRolling_V2Result> _rtnList = __info.GetMthEndRptForeignRolling_V2(rt.pYearMth, rt.pAgentCodeIn, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptRollingShareTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRollingShare").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollingShareResult> _rtnList = __info.GetRptRollingShare(rt.pDate, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptLangResult> _rtnList = __info.GetRptLang(rt.pLang, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetRptTranslatedCodeTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetSettleTranDtlSumByTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlSumByType").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlSumByTypeResult> _rtnList = __info.GetSettleTranDtlSumByType(rt.pYearMth, rt.pSettleTranNo, rt.pAgentCodeIn, rt.pLocationGrp, rt.pLineGrp, rt.pTryRun).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentSummaryCreditTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentSummaryCredit").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentSummaryCreditResult> _rtnList = __info.GetRptAgentSummaryCredit(rt.pAgentCodeIn, rt.pLocationGrp, rt.pShowSubLevel, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentCreditPresetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentCreditPreset").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentCreditPresetResult> _rtnList = __info.GetRptAgentCreditPreset(rt.pAgentCodeIn, rt.pCurrCode, rt.pStatusChar, rt.pCreditStartDateFm, rt.pCreditStartDateTo, rt.pCreditEndDateFm, rt.pCreditEndDateTo, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptComplexDtlSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptComplexDtlSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndRptComplexDtlSumResult> _rtnList = __info.GetMthEndRptComplexDtlSum(rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pLocationGrp, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetFoodDrinkBalSummaryForReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFoodDrinkBalSummaryForReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFoodDrinkBalSummaryForReportResult> _rtnList = __info.GetFoodDrinkBalSummaryForReport(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranDtlSumPointExpDtl_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlSumPointExpDtl_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlSumPointExpDtl_ReportResult> _rtnList = __info.GetSettleTranDtlSumPointExpDtl_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndBPointExp_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndBPointExp_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndBPointExp_ReportResult> _rtnList = __info.GetMthEndBPointExp_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetSettleTranDtlSumDeduct_ReportTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlSumDeduct_Report").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetSettleTranDtlSumDeduct_ReportResult> _rtnList = __info.GetSettleTranDtlSumDeduct_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetRptStoreTypeTranLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptStoreTypeTranLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptStoreTypeTranLstResult> _rtnList = __info.GetRptStoreTypeTranLst((DateTime)rt.pFDate, (DateTime)rt.pTDate, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pCurrCode, rt.pType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OPDB_GetReportOperateCompOptLst_REPORTTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OPDB_GetReportOperateCompOptLst_REPORT").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OPDB.OPDB_GetReportOperateCompOptLst_REPORTResult> _rtnList = __info.OPDB_GetReportOperateCompOptLst_REPORT(ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void IsOperateNewDbFlowTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "IsOperateNewDbFlow").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtn = __info.IsOperateNewDbFlow();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCompNameList_ByCompNoListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompNameList_ByCompNoList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompNameList_ByCompNoListResult> _rtnList = __info.GetCompNameList_ByCompNoList(JsonConvert.DeserializeObject<GetCompNameList_ByCompNoListRt>(_t.wInputJson)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCageNameList_ByCageNoListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCageNameList_ByCageNoList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCageNameList_ByCageNoListResult> _rtnList = __info.GetCageNameList_ByCageNoList(JsonConvert.DeserializeObject<GetCageNameList_ByCageNoListRt>(_t.wInputJson)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLookUpLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookUpLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLookUpLangResult> _rtnList = __info.GetLookUpLang(rt.pType, rt.pCode, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetLookUpTranslatedByCodeTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRoveListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoveListResult> _rtnList = __info.GetRoveList(JsonConvert.DeserializeObject<GetRoveListRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoveDtlListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveDtlList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoveDtlListResult> _rtnList = __info.GetRoveDtlList(JsonConvert.DeserializeObject<GetRoveDtlListRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoveIdentity_ByTranNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveIdentity_ByTranNo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoveIdentity_ByTranNoResult> _rtnList = __info.GetRoveIdentity_ByTranNo(JsonConvert.DeserializeObject<GetRoveIdentity_ByTranNoRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoveIdentity_ByTranNoWithDocTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveIdentity_ByTranNoWithDoc").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoveIdentity_ByTranNoWithDocResult> _rtnList = __info.GetRoveIdentity_ByTranNoWithDoc(JsonConvert.DeserializeObject<GetRoveIdentity_ByTranNoRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }



        [Test()]
        public void GetAgentSummary_ForAgentDataRptTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_ForAgentDataRpt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_ForAgentDataRptResult> _rtnList = __info.GetAgentSummary_ForAgentDataRpt(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentYearMonthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentYearMonth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentYearMonthResult> _rtnList = __info.GetAgentYearMonth(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]

        public void GetRptAgentDataTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentData").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentDataResult> _rtnList = __info.GetRptAgentData(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditTran_ForAgentDataRptTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditTran_ForAgentDataRpt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditTran_ForAgentDataRptResult> _rtnList = __info.GetCreditTran_ForAgentDataRpt(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCompNameByLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCompNameByLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCompNameByLangResult> _rtnList = __info.GetRptCompNameByLang(rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptGroupMarkerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptGroupMarker").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptGroupMarkerResult> _rtnList = __info.GetRptGroupMarker(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCalAgentTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCalAgentType").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCalAgentTypeResult> _rtnList = __info.GetRptCalAgentType(rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pNumOfMonth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDBusinessAssitTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDBusinessAssit").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDBusinessAssitResult> _rtnList = __info.GetRptMDBusinessAssit(rt.pAgentType, rt.pYearMthFrom, rt.pYearMthTo, rt.pMDOnly).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBPlaySettleItemSetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBPlaySettleItemSet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBPlaySettleItemSetResult> _rtnList = __info.GetBPlaySettleItemSet((int)rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pCapitalType, rt.pCustType, rt.pType, rt.pStatus, rt.pAgentCodeIn, rt.pAgentSrcMode,
                                                        rt.pAgentCName, rt.pAgentEName, rt.pTel, rt.pLang, rt.pOpenFrDate, rt.pOpenToDate, rt.pCommRate,
                                                        rt.pDrinkRate, rt.pRollingOnly, rt.pUserLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSalaryPDF_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSalaryPDF_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSalaryPDF_ByAgentCodeInResult> _rtnList = __info.GetSalaryPDF_ByAgentCodeIn(rt.pAgentCodeIn, rt.pYearMth, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }





        [Test()]
        public void GetParamListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetParamList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetParamListResult> _rtnList = __info.GetParamList(JsonConvert.DeserializeObject<GetParamListRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetReportListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetReportListResult> _rtnList = __info.GetReportList(JsonConvert.DeserializeObject<GetReportListRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetReportGrpListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetReportGrpList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetReportGrpListResult> _rtnList = __info.GetReportGrpList(JsonConvert.DeserializeObject<GetReportListRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptLookUpListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptLookUpList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptLookUpResult> _rtnList = __info.GetRptLookUpList(rt.pUserLineGrp, rt.pType, rt.pCode, rt.pActive).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCurrencyListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCurrencyList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCurrencyResult> _rtnList = __info.GetCurrencyList(rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCurrencyCNameTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCurrencyCName").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetCurrencyCName(rt.pCurrCode);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCurrencyCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCurrencyCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetCurrencyCode(rt.pLocation);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetArrayCageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetArrayCage").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string[] _rtnList = __info.GetArrayCage(rt.pLocation, rt.pLocationGrp, rt.pCages);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCagesStrResultTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCagesStrResult").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCagesStrResult(rt.pLocation, rt.pLocationGrp, rt.pCages);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCagesStrByLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCagesStrByLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCagesStrByLang(rt.pLocation, rt.pLocationGrp, rt.pCages);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCagesStrTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCagesStr").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCagesStr(rt.pLocation, rt.pLocationGrp, rt.pCageCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCaggeStrForAllTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCaggeStrForAll").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCaggeStrForAll(rt.pLocation, rt.pLocationGrp, rt.pCageCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCageStrByCageCodeInByLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCageStrByCageCodeInByLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCageStrByCageCodeInByLang(rt.pLocation, rt.pLocationGrp, rt.pCageCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCompaniesStrTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCompaniesStr").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCompaniesStr(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCompaniesStrForAllTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCompaniesStrForAll").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCompaniesStrForAll(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCompaniesStrByCompNoByLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCompaniesStrByCompNoByLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCompaniesStrByCompNoByLang(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCompaniesStrTest1()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCompaniesStr1").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCompaniesStr(rt.pLocation, rt.pLocationGrp, rt.pCompanies);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnCompaniesStrByLangTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnCompaniesStrByLang").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetRptFnCompaniesStrByLang(rt.pLocation, rt.pLocationGrp, rt.pCompanies);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetArrayCompanysTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetArrayCompanys").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string[] _rtnList = __info.GetArrayCompanys(rt.pLocation, rt.pLocationGrp, rt.pCompanies);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAllCompanyNameTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllCompanyName").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetAllCompanyName();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCompanyListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCompanyList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompanyResult> _rtnList = __info.GetRptCompanyList(rt.pCompNo, rt.pLocationGrp, rt.pStatus).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }



        [Test()]
        public void GetCompanyTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompany").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetCompanyResult _rtnList = __info.GetCompany(rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCageListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCageList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCageByCompNoLstResult> _rtnList = __info.GetRptCageList(rt.pCompNo, rt.pCageCodeIn, rt.pStatus).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptSysTableTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptSysTable").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSysTableResult> _rtnList = __info.GetRptSysTable(rt.pItemCode, rt.pTypes).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptSysTableFirstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptSysTableFirst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetSysTableResult _rtn = __info.GetRptSysTableFirst(rt.pItemCode);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSysValueByItemCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysValueByItemCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetSysValueByItemCode(rt.pItemCode);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentResult> _rtnList = __info.GetRptAgentList(rt.pAgentCodeIn, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentListTest1()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentList1").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentResult> _rtnList = __info.GetRptAgentList(rt.pAgentCodeIn, rt.pLineGrp, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentByCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentByCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentResult> _rtnList = __info.GetAgentByCodeIn(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnLocationNameTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnLocationName").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetRptFnLocationName(rt.pCompanies);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnLocationGrpCNameTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnLocationGrpCName").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetRptFnLocationGrpCName(rt.pLocationGrp);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnAgentCNameTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnAgentCName").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetRptFnAgentCName(rt.pAgentCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMainCompNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMainCompNo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                int _rtn = __info.GetMainCompNo(rt.pLocationCompNo, rt.pLocationGrp);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptForeignWinLossCustListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptForeignWinLossCust").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptForeignWinLossCustResult> _rtnList = __info.GetRptForeignWinLossCustList(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss, rt.pShowType,
                rt.pIntroduceModel, rt.pForeingCompRID, rt.pShowCustWinLoss, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptBPlayWinLossCustListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBPlayWinLossCustList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBPlayWinLossCustResult> _rtnList = __info.GetRptBPlayWinLossCustList(rt.pCompNo, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss, rt.pShowType, rt.pIntroduceModel, (long)rt.pBPlayCompRID, rt.pShowCustWinLoss, rt.pIsCompSummary, rt.pRollTranYearMth, rt.pLineGrp, rt.pShowEasyBetBOnly).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentLockListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentLockList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentLockResult> _rtnList = __info.GetRptAgentLockList(rt.pCompNo, rt.pFDate, rt.pTDate, rt.pActionCode, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptvwBonusGiftListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptvwBonusGiftList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBonusGiftResult> _rtnList = __info.GetRptvwBonusGiftList(rt.pFDate, rt.pTDate, rt.pActionCodeIn, rt.pCompNo, rt.pType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptvwBonusPointsLogListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptvwBonusPointsLogList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBonusPointsLogResult> _rtnList = __info.GetRptvwBonusPointsLogList(rt.pYearMonth, rt.pStatusA).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOperateExternalPeriodListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOperateExternalPeriodList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOperateExternalPeriodResult> _rtnList = __info.GetRptOperateExternalPeriodList(rt.pFromDate, rt.pToDate, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptRemittanceTranListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRemittanceTranList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRemittanceTranResult> _rtnList = __info.GetRptRemittanceTranList((int)rt.pCompNo, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptVwAgentRoveTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptVwAgentRoveTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentRoveTranResult> _rtnList = __info.GetRptVwAgentRoveTran(rt.pRowId, rt.pLineGrp, rt.pStatus).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetUserEnquiryLogTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUserEnquiryLog").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptUserEnquiryLogResult> _rtnList = __info.GetUserEnquiryLog(rt.pAgentCodeIn, (DateTime)rt.pFDate, (DateTime)rt.pTDate, rt.pUsrID.ToString(), rt.pUsrName, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIOUPenaltySettleTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUPenaltySettle").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptIOUPenaltySettleResult> _rtnList = __info.GetIOUPenaltySettle(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pLineGrp, rt.pMType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFreezePenaltySettleTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFreezePenaltySettle").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFreezePenaltySettleResult> _rtnList = __info.GetRptFreezePenaltySettle(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pLineGrp, rt.pMType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFollowerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFollower").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFollowerResult> _rtnList = __info.GetRptFollower(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pUsrID.ToString(), rt.pUsrCName, rt.pReject, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptTableFollowerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptTableFollower").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptTableFollowerResult> _rtnList = __info.GetRptTableFollower(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pUsrID == null ? "" : rt.pUsrID.ToString(), rt.pUsrCName, rt.pReject.ToCharArray()[0], rt.pCageCodeIn, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_GetValue_GetRptFollowerTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRptPlaceNotifyTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptPlaceNotifyTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptPlaceNotifyTranResult> _rtnList = __info.GetRptPlaceNotifyTran((int)rt.pCompNo, rt.pAgentCodeIn, rt.pStartDate, rt.pEndDate, rt.pShowConfirmed, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSpecialIOUPenalty_DtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpecialIOUPenalty_Dtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSpecialIOUPenalty_DtlResult> _rtnList = __info.GetSpecialIOUPenalty_Dtl(rt.pCompMainNo, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pRefNo, rt.pGenerateDate,
                            rt.pYearMth, rt.pStartDate, rt.pCutOffDate, rt.pLineGrp, rt.pShowDisable, rt.pShowRemainPenalty, rt.pShowLineGrp,
                            rt.pPreview, rt.pUpdBy, rt.pPenaltyType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMUsrByIdTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMUsrById").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetRptMUsrByIdResult _rtn = __info.GetMUsrById(rt.pRowId);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVwUsrCNameTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVwUsrCName").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetVwUsrCName(rt.pRowId.ToString());

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptVwExpTranListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptVwExpTranList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptExpTranResult> _rtnList = __info.GetRptVwExpTranList((int)rt.pCompNo, rt.pLineGrp, rt.pAgentCodeIn, rt.pCardCode, rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFnLevelListWithFilterListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFnLevelListWithFilterList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFnLevelListWithFilterResult> _rtnList = __info.GetRptFnLevelListWithFilterList(rt.ShareDate, rt.pYearMth, rt.pShowBaseLevel, rt.pBaseOnShareLevel, rt.pFilterAgentCodeIn, rt.pFilterLvlAgentCodeIn, rt.pRequestLevel, rt.pIsSHRMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustStayInfoListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustStayInfoList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCustStayInfoResult> _rtnList = __info.GetCustStayInfoList((int)rt.pCompNo, rt.pLineGrp, rt.pAgentCodeIn, rt.pFromDate, rt.pToDate).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRemoteOperationListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRemoteOperationList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<RemoteMachineModels.RemoteActionDataDisplay> _rtnList = __info.GetRemoteOperationList((int)rt.pCompNo, rt.pFromDateTime, rt.pToDateTime, rt.pType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptRemoteOpListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRemoteOpList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRemoteOperationLstResult> _rtnList = __info.GetRptRemoteOpList((int)rt.pCompNo, rt.pFDate, rt.pTDate, rt.pType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptERollTranListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptERollTranList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptERollTranResult> _rtnList = __info.GetRptERollTranList(rt.pRowId, rt.pTranNo, rt.pAgentCodeIn, rt.pStatus).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlReportTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlReport").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptCreditControlV2Result> _rtnList = __info.GetCreditControlReport(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pLabel, rt.pOnlyOverdue, rt.pIsBookmark, rt.pNotShowHoldComm, rt.pFailFm, rt.pFailTo,
            //        rt.pDisConnectFm, rt.pDisConnectTo, rt.pAppomentFm, rt.pAppomentTo, rt.pDayPassedFm, rt.pDayPassedTo, rt.pNoReturnFm, rt.pNoReturnTo, rt.pOutStandingPenaltyFm, rt.pOutStandingPenaltyTo, rt.pOverdueFm, rt.pOverdueTo,
            //        rt.pOverdueOrderPc, rt.pOverdueAmtPc, rt.pCreditExpDay, rt.pAppomentDateFm, rt.pAppomentDateTo, rt.pFollowDateFm, rt.pFollowDateTo, rt.pSolutionExpDateFm, rt.pSolutionExpDateTo,
            //        rt.pBadDebt, rt.pFreeze, rt.pShowAll, rt.pHasPlan, rt.pNoPlan, rt.pAppomentStatus, rt.pDate,
            //        rt.pContactMethod, rt.pResponseStatus, rt.pStoreNo, rt.pNonNotice, rt.pSmallAmount, rt.pIsAttention, rt.pCreditFull, rt.pFirstCreditMarkerExpire, rt.pOnlyerest, rt.pIsGroup, rt.pHoldComm,
            //        rt.pWithoutFreezeAmt, rt.pDayMissingContactFm, rt.pDayMissingContactTo, rt.pSuccessFm, rt.pSuccessTo, rt.pLineGrp).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetCalcChipTranInterestTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCalcChipTranInterest").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<CalcChipTranInterestResult> _rtnList = __info.GetCalcChipTranInterest(rt.pYear, rt.pMonth, rt.pConfirmUpdate, rt.pGenerateData, rt.pRowCompNo, rt.pRowCageCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMCompanyLocationCNameByLocationGrpTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMCompanyLocationCNameByLocationGrp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetMCompanyLocationCNameByLocationGrp(rt.pLocationGrp);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptExpTranByFilterTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptExpTranByFilter").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptExpTranByFilterResult> _rtnList = __info.GetRptExpTranByFilter(rt.pLineGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn,
          rt.pExpCode, rt.pPrtGrp, rt.pFromDate, rt.pToDate, rt.pVoucherNo, rt.pRoomNo, rt.pExpGroup, rt.pExpSite, rt.pLocationGrp, rt.pCurrCode, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetVwExpTranAgentCodeInByFilterTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVwExpTranAgentCodeInByFilter").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetRptExpTranAgentCodeInByFilterResult> _rtnList = __info.GetVwExpTranAgentCodeInByFilter(rt.pLineGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn,
        //  rt.pExpCode, rt.pPrtGrp, rt.pFromDate, rt.pToDate, rt.pVoucherNo, rt.pRoomNo, rt.pExpGroup, rt.pExpSite).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetMSettlePeriodMaxYearMonthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMSettlePeriodMaxYearMonth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetMSettlePeriodMaxYearMonth(rt.dt);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptPlaceCustTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptPlaceCust").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptPlaceCustResult> _rtnList = __info.GetRptPlaceCust(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pLineGrp, rt.pDate, rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptVwCustWinLossTranDisplayTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCustWinLossTranDisplay").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCustWinLossTranDisplayResult> _rtnList = __info.GetRptVwCustWinLossTranDisplay(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pLineGrp, rt.pDate).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollingSumDailyTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingSumDaily").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollingSumDailyResult> _rtnList = __info.GetRollingSumDaily(rt.pAgentLevel, rt.pAgentCodeIn, rt.pCages, rt.pShowLineGrp, rt.pShowSubLevel, rt.pCompanies,
                rt.pDate, rt.pIncludeOthLineGrp, rt.pLineGrp, rt.pGroupByCardCode, rt.pShowTour, rt.pRtnCur, rt.pLocationGrp, rt.pChipType,
                rt.pChipCode, rt.pCurrCode, rt.pPlayType, rt.pCustTypeString, rt.pIsCompAcc, rt.pAgentCodeIn_CompRelate, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFBPlayWinLossCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFBPlayWinLossComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFBPlayWinLossCompResult> _rtnList = __info.GetRptFBPlayWinLossComp(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss,
                    rt.pShowType, rt.pIntroduceMode, rt.pBPlayCompRID, rt.pShowCustWinLoss).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetChipTranAmtByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipTranAmtByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptChipTranAmtByCodeInResult> _rtnList = __info.GetChipTranAmtByAgentCodeIn(rt.pTranType, rt.pType, rt.pLineGrp, rt.pFromDate, rt.pToDate, (int)rt.pCompNo, rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCounterBalV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterBalV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterBalV2Result> _rtnList = __info.GetCounterBalV2(rt.pType, rt.pCompNo, rt.pCageCodeIn, rt.pDateString, rt.pShift,
            rt.pCounter, rt.pTranNo, rt.pNNChip_Cur, rt.pNNChip_Safes, rt.pCChip_Cur, rt.pCChip_Safes, rt.pCompCapital, rt.pCompCapital_Lend,
            rt.pStoreChip_Lend, rt.pCash, rt.pCheque, rt.pIOU, rt.pLineGrp, rt.pCurrCode, rt.pShowType, rt.pShipCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetCounterBalV3Test() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCounterRollInfoV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterRollInfoV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterRollInfoV2Result> _rtnList = __info.GetCounterRollInfoV2((int)rt.pCompNo, rt.pCageCodeIn, (DateTime)rt.pDate, rt.pShift, rt.pLineGrp, rt.pGroupByCardCode, rt.pCounterChipCode, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCounterBalV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCounterBalV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCounterBalV2Result> _rtnList = __info.GetRptCounterBalV2(rt.pCompanies, rt.pCageCodeIn, (DateTime)rt.pDate, rt.pLineGrp, rt.pIsAllLine, rt.pIsViewAll, rt.pCurrCode, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCounterBalRollInfoV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCounterBalRollInfoV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCounterBalRollInfoV2Result> _rtnList = __info.GetRptCounterBalRollInfoV2(rt.pCompanies, rt.pCages, (DateTime)rt.pDate, rt.pLineGrp, rt.pIsAllLine, rt.pIsViewAll, rt.pCurrCode, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleInstantRptHeaderTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptHeader").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<SetSettleInstantResult> _rtnList = __info.GetSettleInstantRptHeader(rt.pCompNo, rt.pDate, rt.pShift, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pCompLst,
                                                        rt.pCommRateLst, rt.pMode, rt.pSettleTranNo, rt.pUpdBy.ToString(), rt.pDeductExpOpt,
                                                        rt.pInstantCardCodeIn, rt.pPaidAtMacau, (decimal)rt.pCommToHKDFxRate, rt.pLocationGrp, (decimal)rt.pGlobalPointFxRate, rt.pCurrLst, rt.pCustomerRid, rt.pRemark,
                                                        rt.pSettleType, rt.pDrinkRateLst, rt.pInstantCardCodeInBPlay, rt.pPlayTypeCardLst, rt.pCompCurrencyLst, rt.pCommRateMILst).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetSettleInstantRptHeaderV2Test() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptHeaderV2").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<SetSettleInstantV2Result> _rtnList = __info.GetSettleInstantRptHeaderV2(rt.pCompNo, rt.pDate, rt.pShift, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp,
        //                                                rt.pMode, rt.pSettleTranNo, rt.pUpdBy.ToString(), rt.pDeductExpOpt,
        //                                                rt.pInstantCardCodeIn, rt.pPaidAtMacau, (decimal)rt.pCommToHKDFxRate, rt.pLocationGrp, (decimal)rt.pGlobalPointFxRate, rt.pCurrLst, rt.pCustomerRid, rt.pRemark,
        //                                                rt.pSettleType, rt.pInstantCardCodeInBPlay, rt.pCompCurrencyLst, rt.pAuthBy, rt.pCageCodeIn, rt.pCounter).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetSettleInstantRptTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRpt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleInstantPrintOutResult> _rtnList = __info.GetSettleInstantRpt(rt.pYearMth, rt.pLineGrp, rt.pShowType, rt.pSettleTranNo, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleInstantRptV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleInstantPrintOutV2Result> _rtnList = __info.GetSettleInstantRptV2(rt.pYearMth, rt.pLineGrp, rt.pShowType, rt.pSettleTranNo, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetSettleInstantRptDetailTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptDetail").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<SetSettleInstantResult> _rtnList = __info.GetSettleInstantRptDetail(rt.pCompNo, rt.pDate, rt.pShift, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pCompLst,
        //                                                                     rt.pCommRateLst, rt.pMode, rt.pSettleTranNo, rt.pUpdBy.ToString(), rt.pDeductExpOpt, rt.pInstantCardCodeIn,
        //                                                                     rt.pPaidAtMacau, (decimal)rt.pCommToHKDFxRate, rt.pLocationGrp, (decimal)rt.pGlobalPointFxRate, rt.pCurrLst,
        //                                                                     rt.pCustomerRid, rt.pRemark, rt.pSettleType, rt.pDrinkRateLst, rt.pInstantCardCodeInBPlay,
        //                                                                     rt.pPlayTypeCardLst, rt.pCompCurrencyLst, rt.pCommRateMILst).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetSettleInstantRptDetailV2Test() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptDetailV2").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<SetSettleInstantV2Result> _rtnList = __info.GetSettleInstantRptDetailV2(rt.pCompNo, rt.pDate, rt.pShift, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp,
        //                                                                     rt.pMode, rt.pSettleTranNo, rt.pUpdBy.ToString(), rt.pDeductExpOpt, rt.pInstantCardCodeIn,
        //                                                                     rt.pPaidAtMacau, (decimal)rt.pCommToHKDFxRate, rt.pLocationGrp, (decimal)rt.pGlobalPointFxRate, rt.pCurrLst,
        //                                                                     rt.pCustomerRid, rt.pRemark, rt.pSettleType, rt.pInstantCardCodeInBPlay,
        //                                                                     rt.pCompCurrencyLst, rt.pAuthBy, rt.pCageCodeIn, rt.pCounter).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetCurrCodeLocationGrpTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCurrCodeLocationGrp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetCurrCodeLocationGrp(rt.pLocationGrp);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLocationGrpByCompNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLocationGrpByCompNo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetLocationGrpByCompNo((int)rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetNewAgentCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNewAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetNewAgentCodeListResult> _rtnList = __info.GetNewAgentCode(rt.pAgentCode, rt.pFromNum, rt.pToNum).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void Get20ERollTranDtl_reportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "Get20ERollTranDtl_report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRpt20ERollTranDtlResult> _rtnList = __info.Get20ERollTranDtl_report().ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetExpenseBF_SumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseBF_Sum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptExpenseBF_SumResult> _rtnList = __info.GetExpenseBF_Sum(rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pLineGrp, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMOperateCompListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMOperateCompList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMOperateCompResult> _rtnList = __info.GetMOperateCompList(rt.pRowId, rt.pCompGroup, rt.pStatusChar, rt.pIsoutside).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCNameByGetMOperateCompListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCNameByGetMOperateCompList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetCNameByGetMOperateCompList(rt.pRowId, rt.pCompGroup, rt.pStatusChar, rt.pIsoutside);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRolling").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollingResult> _rtnList = __info.GetRptRolling(rt.pType, rt.pCompanies, rt.pFAgentCode, rt.pTAgentCode, rt.pFDate, rt.pTDate,
            rt.pYrMth, rt.pYear, rt.pLineGrp, rt.pGrpCardMode, rt.pIsAllLine, rt.pIsViewAll).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptChipTranDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptChipTranDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptChipTranDtlResult> _rtnList = __info.GetRptChipTranDtl((int)rt.pCompNo, rt.pAgentCodeIn, rt.pFromDate, rt.pToDate, rt.pIBType, rt.pLineGrp, rt.pRefNo, rt.pIsInternal, rt.pLocation, (int)rt.pCustomerRid, rt.pLangCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollEnq_GrpTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollEnq_Grp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollEnq_GrpResult> _rtnList = __info.GetRollEnq_Grp(rt.pAgentCodeIn, rt.pCompStr, rt.pStartDate, rt.pEndDate, rt.pYearMth,
            rt.pRollingAmt, rt.pRecType, rt.pLineGrp, rt.pShowLevel, rt.pRtnCur, rt.pLocationGrp, rt.pChipType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollEnqTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollEnq").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollEnqResult> _rtnList = __info.GetRollEnq(rt.pAgentCodeIn, rt.pCompStr, rt.pFromDate, rt.pToDate, rt.pYearMth, rt.pRollingAmt, rt.pRecType, rt.pLineGrp, rt.pRtnCur, rt.pLocationGrp, rt.pChipType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgWLByGreatThanAmtTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgWLByGreatThanAmt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgWLByGreatThanAmtResult> _rtnList = __info.GetAgWLByGreatThanAmt((int)rt.pCompNo, rt.pCageCodeIn, rt.pFAgentCode, rt.pTAgentCode, rt.pFDate, rt.pTDate, rt.pAmt, rt.pSearchType, rt.pShift, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMthEndExpense2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMthEndExpense2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndExpense2Result> _rtnList = __info.GetRptMthEndExpense2(rt.pLocationGrp, rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMthEndExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMthEndExpense").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndExpenseResult> _rtnList = __info.GetRptMthEndExpense(rt.pLocationGrp, rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMthEndExpenseDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMthEndExpenseDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndExpenseDtlResult> _rtnList = __info.GetRptMthEndExpenseDtl(rt.pLocationGrp, rt.pAgentCodeIn, rt.pYear, rt.pMonth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndExpenseDtl_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndExpenseDtl_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndExpenseDtl_ReportResult> _rtnList = __info.GetMthEndExpenseDtl_Report(rt.pLocationGrp, rt.pAgentCodeIn, rt.pYear, rt.pMonth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptHeader_V2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptHeader_V2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEnd_V2Result> _rtnList = __info.GetMthEndRptHeader_V2(rt.pCompNo, rt.pCageCodeIn, rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode, rt.pLocationGrp, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndRptDetail_V2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptDetail_V2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEnd_V2Result> _rtnList = __info.GetMthEndRptDetail_V2(rt.pCompNo, rt.pCageCodeIn, rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode, rt.pLocationGrp, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranDtlFxRateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlFxRate").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlFxRateResult> _rtnList = __info.GetSettleTranDtlFxRate(rt.pAgentCodeIn, rt.pLocationGrp, rt.pSettleTranNo).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetChipCompNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipCompNo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetChipCompNoResult> _rtnList = __info.GetChipCompNo(rt.pCompNo).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCounterChipCompNoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterChipCompNo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterChipCompNoResult> _rtnList = __info.GetCounterChipCompNo(rt.pCompNo, rt.pShowType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetWrittenLangByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetWrittenLangByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetWrittenLangByAgentCodeIn(rt.pAgentCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCompWinLossTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCompWinLossTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCompWinLossTranResult> _rtnList = __info.GetRptCompWinLossTran(rt.pLocation, (int)rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCompWinLossTran_RollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCompWinLossTran_Rolling").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCompWinLossTran_RollingResult> _rtnList = __info.GetRptCompWinLossTran_Rolling(rt.pLocation, (int)rt.pCompNo, rt.pYearMth, rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCurrShiftYearMthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCurrShiftYearMth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetRptCurrShiftYearMth();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVwCustWinLossTranByCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVwCustWinLossTranByComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTranByCompResult> _rtnList = __info.GetVwCustWinLossTranByComp(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPlaceExcludeLineGrpTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPlaceExcludeLineGrp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtn = __info.GetPlaceExcludeLineGrp(rt.pLineGrp, rt.pYearMth, (int)rt.pCompNo, rt.pCageCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCheckMthEndCommBalTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckMthEndCommBal").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<spqCheckMthEndCommBalResult> _rtnList = __info.GetCheckMthEndCommBal(rt.pYearMth, rt.pRateCheckList, rt.pLineGrp, rt.pLocationGrp, rt.pIsTryRun).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptOutstandingCommTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptOutstandingComm").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptOutstandingCommResult> _rtnList = __info.GetRptOutstandingComm(rt.pFmYearMth, rt.pToYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCounterBalTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCounterBal").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCounterBalResult> _rtnList = __info.GetCounterBal(rt.pType, rt.pCompNo, rt.pCageCodeIn, rt.pDateString, rt.pShift,
             rt.pCounter, rt.pTranNo, rt.pNNChip_Cur, rt.pNNChip_Safes, rt.pCChip_Cur, rt.pCChip_Safes, rt.pCompCapital, rt.pCompCapital_Lend,
             rt.pStoreChip_Lend, rt.pCash, rt.pCheque, rt.pIOU, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditTranReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditTranReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCreditTranResult> _rtnList = __info.GetCreditTranReport(rt.pAgentCodeIn, rt.pIncludeAll, rt.puCredit, rt.puCreditShare, rt.pShareCredit, rt.pMthInt,
                         (int)rt.pCompNo, rt.pType, rt.pLineGrp, rt.pCashLoan, rt.pYellowCredit, rt.pForeignCredit, rt.pIncludeDownLine, rt.pDirectCreditAcc,
                         rt.pIsLvl2Credit, rt.pSearchType, rt.pFDate, rt.pTDate, rt.pForeignCapital, rt.pDisplayInactiveAccount, rt.pDeductFreezeM, rt.pNoBadDebts).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCreditIsDirectAccExpireTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCreditIsDirectAccExpire").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCreditIsDirectAccExpireResult> _rtnList = __info.GetRptCreditIsDirectAccExpire(rt.pFDate, rt.pTDate, rt.pYearMth, rt.pIncludeAll, rt.pDirectCreditAcc, rt.pDisplayInactiveAccount, rt.pNoBadDebts, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentExpenseWithoutRollingListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentExpenseWithoutRollingList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentExpNoRollingLstResult> _rtnList = __info.GetAgentExpenseWithoutRollingList(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pYearMth, rt.pLineGrp, rt.pDateTime).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentFirstCheckInInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "spqGetAgentFirstCheckInInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentFirstCheckInInfoResult> _rtnList = __info.GetAgentFirstCheckInInfo(rt.pCapitalAmt, rt.pShareGrp, rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pSearchType, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentInfoResult> _rtnList = __info.GetAgentInfo(rt.pFCreateDate, rt.pTCreateDate, rt.pLineGrp, rt.pAgentCodeIn, rt.pIncludeAll, rt.pStoreNegative).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentLevelInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentLevelInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentLevelInfoResult> _rtnList = __info.GetRptAgentLevelInfo(rt.pFCreateDate, rt.pTCreateDate, rt.pLineGrp, rt.pAgentCodeIn, rt.pIncludeAll).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentNegativeStoreTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentNegativeStore").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentNegativeStoreResult> _rtnList = __info.GetRptAgentNegativeStore(rt.pFCreateDate, rt.pTCreateDate, rt.pLineGrp, rt.pAgentCodeIn, rt.pIncludeAll).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentLeveListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentLevelList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentLevelListResult> _rtnList = __info.GetAgentLeveList(rt.pAgentCodeIn, rt.pLineGrp, rt.pMonth, rt.pYear).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgWLYearMthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgWLYearMth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgWLYearMthResult> _rtnList = __info.GetAgWLYearMth(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn, rt.pYearMth, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBFControlLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBFControlLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBFControlLstResult> _rtnList = __info.GetBFControlLst(rt.pAgentCodeIn, rt.pItemGrp, rt.pAssignedCompNo, rt.pIsMgr, rt.pRecType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCRM30ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCRM30Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCRM30Result> _rtnList = __info.GetCRM30Report(rt.pAPIName, rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn, rt.pFromDate, rt.pToDate, rt.pYearMth, rt.pYear,
            rt.pSeason, rt.pCreditAmt, rt.pPageNo, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetExpenseBFTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseBF").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptExpenseBFResult> _rtnList = __info.GetExpenseBF(rt.pLocation, rt.pLocationGrp, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pShowSettle,
                                                 rt.pShowCurrent, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetFoodDrinkBFTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFoodDrinkBF").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFoodDrinkBFResult> _rtnList = __info.GetFoodDrinkBF((int)rt.pCompNo, rt.pCageCodeIn, rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pExpirePeriod, rt.pShowSettle,
                                                 rt.pShowCurrent, rt.pLineGrp, rt.pLocationGrp, rt.pIsSHRMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMembershipComplexTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMembershipComplex").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMembershipComplexResult> _rtnList = __info.GetRptMembershipComplex(rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHaveStoreChipNotRollingByHourTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHaveStoreChipNotRollingByHour").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHaveStoreChipNotRollingByHourResult> _rtnList = __info.GetHaveStoreChipNotRollingByHour((int)rt.pCompNo, rt.pCageCodeIn, rt.pFAgentCode, rt.pTAgentCode, rt.pHour, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptIOUPenalty_DtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptIOUPenalty_Dtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptIOUPenalty_DtlResult> _rtnList = __info.GetRptIOUPenalty_Dtl(rt.pCompMainNo, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pRefNo, rt.pGenerateDate,
                             rt.pYearMth, rt.pStartDate, rt.pCutOffDate, rt.pLineGrp, rt.pShowDisable, rt.pShowRemainPenalty, rt.pShowLineGrp,
                             rt.pPreview, rt.pUpdBy).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIOUPenaltyStatusTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUPenaltyStatus").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptIOUPenaltyStatusResult> _rtnList = __info.GetIOUPenaltyStatus(rt.pAgentCodeIn, rt.pYear, rt.pMonth,
                                                                              rt.pShowSettle, rt.pLineGrp, rt.pShowLineGrp, rt.pPenaltyType, rt.pShowSubLevel).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptFreezePenaltyStatusTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptFreezePenaltyStatus").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptFreezePenaltyStatusResult> _rtnList = __info.GetRptFreezePenaltyStatus(rt.pAgentCodeIn, rt.pYear, rt.pMonth,
                                                                              rt.pLineGrp, rt.pShowLineGrp, rt.pPenaltyType, rt.pShowSubLevel, rt.pCutOffDate, rt.pUsePeriod).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIOUWarnListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUWarnList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOUWarnListResult> _rtnList = __info.GetIOUWarnList(rt.pAgentCodeIn, rt.pTranType, rt.pShowSubLevel, rt.pShowOverDue, rt.pCutOffDate, rt.pShowLevel,
                                                             rt.pShowLineGrp, rt.pOverDueDays, rt.pLineGrp, rt.pGenSMS, rt.pUpdBy, rt.pMType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMarkerListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMarkerList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMarkerListResult> _rtnList = __info.GetMarkerList(rt.pAgentCodeIn, rt.pCompLst, rt.pCageCodeIn, rt.pRefNo, rt.pShowSubLevel, rt.pLineGrp, rt.pShowOverDueOnly,
                                                           rt.pCutOffDate, rt.pShowLineGrp, rt.pIncludeOthLineGrp, rt.pType, rt.pIOUSource, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMakrerListTran2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMakrerListTran2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMarkerListTranResult> _rtnList = __info.GetMakrerListTran2(rt.pAgentCodeIn, rt.pCompLst, rt.pCageCodeIn, rt.pFDate, rt.pTDate, rt.pRefNo, rt.pShowSubLevel,
                                                           rt.pLineGrp, rt.pType, rt.pIOUSource, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMarkerReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMarkerReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMarkerResult> _rtnList = __info.GetMarkerReport(rt.pAgentCodeIn, rt.pIOUType, rt.pTranType, rt.pShowSubLevel, rt.pCompLst, rt.pCageCodeIn, rt.pRefNo, rt.pDate,
                                     rt.pShift, rt.pLineGrp, rt.pShowLevel, rt.pShowOverDueOnly, rt.pShowLineGrp, rt.pIncludeOthLineGrp, rt.pOverDueDays, rt.pType, rt.pIOUSource, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMarkerReturnTypeListTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMarkerReturnTypeList").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptMarkerReturnTypeLstResult> _rtnList = __info.GetMarkerReturnTypeList(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pCompLst, rt.pCageCodeIn, rt.pFDate, rt.pTDate, rt.pRefNo,
            //                     rt.pReturnType, rt.pUseCurDateTimeFilter, rt.pLineGrp, rt.pType, rt.pMarkerType, rt.pSettleDate, rt.pIOUSource, rt.pLang).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetMarkerTran2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMarkerTran2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMarkerTranResult> _rtnList = __info.GetMarkerTran2(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pCompLst, rt.pCageCodeIn, rt.pFDate, rt.pTDate, rt.pIOUGroup, rt.pRefNo,
            rt.pLineGrp, rt.pType, rt.pIOUSource, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMarker_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMarker_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMarker_ReportResult> _rtnList = __info.GetMarker_Report(rt.pAgentCodeIn, rt.pIOUType, rt.pTranType, rt.pShowSubLevel, rt.pCompLst, rt.pCageCodeIn, rt.pRefNo, rt.pDate,
                                     rt.pShift, rt.pLineGrp, rt.pShowLevel, rt.pShowOverDueOnly, rt.pShowLineGrp, rt.pIncludeOthLineGrp, rt.pOverDueDays, rt.pType, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthAccTypeUpDnTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthAccTypeUpDn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthAccTypeUpDnResult> _rtnList = __info.GetMthAccTypeUpDn(rt.pFAgentCode, rt.pTAgentCode, rt.pFDate, rt.pTDate, rt.pStatus, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetMthEndInfoTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndInfo").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<SetMthEndInfoResult> _rtnList = __info.GetMthEndInfo(rt.pCompNo, rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pTranType, rt.pIsSummary, rt.pCreateRec,
        //    rt.pTryRunMode, rt.pLocationGrp, rt.pGlobalPointFxRate, rt.pFxRate_ForeignToHKD, rt.pUpdBy, rt.pCurrFxRateLst).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetMthEndRptHeaderTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndRptHeader").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndResult> _rtnList = __info.GetMthEndRptHeader(rt.pCompNo, rt.pCageCodeIn, rt.pYearMonth, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsSHRMode, rt.pLocationGrp, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollChkSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollChkSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                rt.pYearMth = rt.pYear + rt.pMonth;
                List<GetRollChkSumResult> _rtnList = __info.GetRollChkSum(rt.pAgentCodeIn, rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollingListDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingListDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollingLstDtlResult> _rtnList = __info.GetRollingListDtl(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pCompLst, rt.pCageCodeIn, rt.pShiftDate, rt.pShift, rt.pFDate,
            rt.pTDate, rt.pIncludeOthLineGrp, rt.pYearMth, rt.pLineGrp, rt.pGroupByCardCode, rt.pShowTour, rt.pRtnCur, rt.pLocationGrp, rt.pChipType,
            rt.pChipCode, rt.pCurrCode, rt.pPlayType, rt.pCustTypeString, rt.pAgentCodeIn_CompRelate, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollingListDtlV2Test()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingListDtlV2").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRollingListDtlV2Result> _rtnList = __info.GetRollingListDtlV2(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pCompLst, rt.pShiftDate, rt.pShift, rt.pFDate,
            //rt.pTDate, rt.pIncludeOthLineGrp, rt.pYearMth, rt.pLineGrp, rt.pGroupByCardCode, rt.pShowTour, rt.pRtnCur, rt.pLocationGrp, rt.pCounterChipCode,
            //rt.pShowType).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetRollingSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollingSumResult> _rtnList = __info.GetRollingSum(rt.pAgentLevel, rt.pAgentCodeIn, rt.pShowLineGrp, rt.pShowSubLevel, rt.pCompLst, rt.pCageCodeIn, rt.pFromDate,
            rt.pToDate, rt.pYearMth, rt.pRollingAmt, rt.pIncludeOthLineGrp, rt.pLineGrp, rt.pGroupByCardCode, rt.pGroupByMType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptRollRatioEnqTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRollRatioEnq").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollRatioEnqResult> _rtnList = __info.GetRptRollRatioEnq(rt.pAgentCodeIn, rt.pCompLst, rt.pCageCodeIn, rt.pFromDate, rt.pToDate, rt.pYearMth, rt.pIncludeOthLineGrp, rt.pLineGrp,
            rt.pGroupByCardCode, rt.pShowTour, rt.pChipType, rt.pChipCode, rt.pCurrCode, rt.pPlayType, rt.pCustTypeString, rt.pAmt, rt.pAgentCodeIn_CompRelate).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccAppFormTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccAppForm").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAccAppFormResult> _rtnList = __info.GetRptAccAppForm(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocument").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentResult> _rtnList = __info.GetDocument(JsonConvert.DeserializeObject<GetDocumentByRowIDRt>(_t.wInputJson)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByRowIDResult> _rtnList = __info.GetDocumentByRowID(JsonConvert.DeserializeObject<GetDocumentByRowIDRt>(_t.wInputJson)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetDocumentTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDocument").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? pErrCode = null;
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<SetDocumentResult> _rtnList = __info.SetDocument(JsonConvert.DeserializeObject<SetDocumentRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetRptMthEndExpenseSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMthEndExpenseSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndExpenseSumResult> _rtnList = __info.GetRptMthEndExpenseSum(rt.pAgentCodeIn, rt.pYear, rt.pMonth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentCardCreditAmtTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentCardCreditAmt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentCardCreditAmtResult> _rtnList = __info.GetRptAgentCardCreditAmt(rt.pAgentCodeIn, rt.pHolderName, rt.pCardNo, rt.pStatus, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccQueFormTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccQueForm").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetRptAccQueFormDataResult _rtn = __info.GetRptAccQueForm(rt.pAgentCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptExpTranDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptExpTranDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptExpTranDtlResult> _rtnList = __info.GetRptExpTranDtl(rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCreditControlDailyFollowTipsTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCreditControlDailyFollowTips").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlDailyFollowTipsResult> _rtnList = __info.GetRptCreditControlDailyFollowTips(rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void Add_ErrorLogTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRptAccQueFormByDateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccQueFormByDate").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAccQueFormDataByDateResult> _rtnList = __info.GetRptAccQueFormByDate(rt.pFromDate, rt.pToDate, rt.pVersion, rt.pCompLst, rt.pLineGrp, rt.pQ1Ans, rt.pQ2Ans, rt.pQ3Ans, rt.pQ4Ans, rt.pQ5Ans).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptIOUPenaltySetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptIOUPenaltySet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptIOUPenaltySetResult> _rtnList = __info.GetRptIOUPenaltySet(rt.pLineGrp, rt.pShareGroup, rt.pAgentCodeIn_Share, rt.pAgentCodeIn, rt.pCompLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptEMIDepositWithdrawTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptEMIDepositWithdraw").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptEMIDepositWithdrawResult> _rtnList = __info.GetRptEMIDepositWithdraw(rt.pUsrID.ToString(), rt.pUsrCName, rt.pFromDate, rt.pToDate, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptForeignWinLossCustListV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptForeignWinLossCustListV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptForeignWinLossCustV2Result> _rtnList = __info.GetRptForeignWinLossCustListV2(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pShowCompWinLoss, rt.pShowType, rt.pForeingCompRID, rt.pShowCustWinLoss).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTargetRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTargetRolling").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTargetRollingResult> _rtnList = __info.GetTargetRolling(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccountingSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingSummary").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAccountingSummaryResult> _rtnList = __info.GetRptAccountingSummary(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetNumOfCustomersTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNumOfCustomers").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetNumOfCustomersResult> _rtnList = __info.GetNumOfCustomers(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccountingSummaryDailyAmtTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingSummaryDailyAmt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAccountingSummaryDailyAmtResult> _rtnList = __info.GetRptAccountingSummaryDailyAmt((DateTime)rt.pDate, rt.pYearMth, rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccountingSummaryMonthAmtTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingSummaryMonthAmt").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAccountingSummaryMonthAmtResult> _rtnList = __info.GetRptAccountingSummaryMonthAmt((DateTime)rt.pDate, rt.pYearMth, rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDWinLossInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDWinLossInfoResult> _rtnList = __info.GetRptMDWinLossInfo(rt.pAgentCodeIn, rt.pShowSubLevel).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentCredit_AgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_AgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCredit_AgentCodeInResult> _rtnList = __info.GetAgentCredit_AgentCodeIn(rt.pAgentCodeIn, rt.pLineGrp, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentByCategoryTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByCategoryType").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByCategoryTypeResult> _rtnList = __info.GetDocumentByCategoryType(rt.pRefID, rt.pCategory, rt.pType, rt.pPageSize, rt.pPageNum).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDWinLossMthDtl()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossMthDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDWinLossMthDtlResult> _rtnList = __info.GetRptMDWinLossMthDtl(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pLocation).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetRptMDWinLossMthDtlTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossMthDtl").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetRptMDWinLossMthDtlResult> _rtnList = __info.GetRptMDWinLossMthDtl(rt.pAgentCodeIn, rt.pShowSubLevel).ToList();

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetRptMDBusinessInfoResultTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDBusinessInfoResult").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDBusinessInfoResult> _rtnList = __info.GetRptMDBusinessInfoResult(rt.pIsCurMarketRate, rt.pTeam, rt.pYearMth, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDBusinessAmtResultTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDBusinessAmtResult").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDBusinessAmtResult> _rtnList = __info.GetRptMDBusinessAmtResult().ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptBPlaySHRSettleDrinkInOutResultTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBPlaySHRSettleDrinkInOut").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBPlaySHRSettleDrinkInOutResult> _rtnList = __info.GetRptBPlaySHRSettleDrinkInOutResult(rt.pYearMth,
                   rt.pAgentCodeIn, rt.pLocationGrp, rt.pIsTryMonthEnd, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentTypeLogTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentTypeLog").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentTypeLogResult> _rtnList = __info.GetRptAgentTypeLog(rt.pAgentCodeIn, rt.pFDate, rt.pTDate).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCustomerConfirmedTelebetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCustomerConfirmedTelebet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCustomerConfirmedTelebetResult> _rtnList = __info.GetRptCustomerConfirmedTelebet(rt.pLocationGrp, (int)rt.pCompNo, rt.pAgentCodeIn, rt.pFmDateTime,
                                                            rt.pToDateTime, rt.pRequestStatus).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetShiftUserLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShiftUserLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShiftUserLstResult> _rtnList = __info.GetShiftUserLst((int)rt.pCompNo, rt.pCageCodeIn, rt.pFmDate, rt.pToDate, rt.pLineGrp, rt.pSort, rt.pPageNum, rt.pPageSize,
                rt.pDept, rt.pType, rt.pOperateLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptEasyBetTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptEasyBet").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetRptEasyBetResult> _rtnList = __info.GetRptEasyBet(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pAlreadyExit).ToList();

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetRptMthEndEasyBetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMthEndEasyBet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMthEndEasyBetResult> _rtnList = __info.GetRptMthEndEasyBet(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoveTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetRoveTranResult _rtnList = __info.GetRoveTran(rt.pRowId);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoveTranDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveTranDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                GetRoveTranDtlResult _rtnList = __info.GetRoveTranDtl(rt.pRowId);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoveIdentityTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoveIdentity").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoveIdentityResult> _rtnList = __info.GetRoveIdentity(rt.pRowId, rt.pUpdateUserRid).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetRptMDWinLossInfoV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossInfoV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDWinLossInfoV2Result> _rtnList = __info.GetRptMDWinLossInfoV2(rt.pAgentCodeIn, rt.pShowSubLevel).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //20180412
        [Test()]
        public void GetAgentRelationTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelation").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentRelationResult> _rtnList = __info.GetAgentRelation(rt.pAgentCodeIn, rt.pOtherAgent).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentCreditV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_AgentCodeIn_V2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCredit_AgentCodeIn_V2Result> _rtnList = __info.GetAgentCreditV2(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentCreditPreset_AgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditPreset_AgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCreditPreset_AgentCodeInResult> _rtnList = __info.GetAgentCreditPreset_AgentCodeIn(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDLabelTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDLabel").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDLabelResult> _rtnList = __info.GetRptMDLabel(rt.pAgentCodeIn).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentContactCountTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentContactCount").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentContactCountResult> _rtnList = __info.GetAgentContactCount(rt.pAgentCodeIn, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentContactDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentContactDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentContactDtlResult> _rtnList = __info.GetAgentContactDtl(rt.pAgentCodeIn, rt.pRecordCnt, rt.pLang).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentPointExpTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPointExp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentPointExpResult> _rtnList = __info.GetAgentPointExp(rt.pAgentCodeIn, rt.pYearMth, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptGamblingIOUTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptGamblingIOU").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptGamblingIOUResult> _rtnList = __info.GetRptGamblingIOU(rt.pCurDateFrom, rt.pCurDateTo, rt.pCompNo, rt.pRefNo, rt.pCompLocation, rt.pCompLocationGrp, rt.pCageCodeIn, rt.pAgentCodeIn, rt.pBorrower).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptRollingNationLogTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptRollingNationLog").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptRollingNationLogResult> _rtnList = __info.GetRptRollingNationLog(rt.pCompNo.ToString(), rt.pCageCodeIn, rt.pFDate.GetValueOrDefault(), rt.pTDate.GetValueOrDefault(), rt.pUsrID.ToString()).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptEasyBetRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptEasyBetRolling").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptEasyBetRollingResult> _rtnList = __info.GetRptEasyBetRolling(rt.pAgentCodeIn, rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptEasyBetRollingSumByCageTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptEasyBetRollingSumByCage").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptEasyBetRollingSumByCageResult> _rtnList = __info.GetRptEasyBetRollingSumByCage(rt.pAgentCodeIn, rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBPlayCommissionSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBPlayCommissionSummary").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBPlayCommissionSummaryResult> _rtnList = __info.GetBPlayCommissionSummary(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRun).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccQueFormDataSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccQueFormDataSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAccQueFormDataSumResult> _rtnList = __info.GetRptAccQueFormDataSum(rt.pFromDate, rt.pToDate, rt.pVersion, rt.pCompNo.ToString(), rt.pQ1Ans, rt.pQ2Ans, rt.pQ3Ans, rt.pQ4Ans, rt.pQ5Ans).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIOUNewCreditDayUpdateHistoryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUNewCreditDayUpdateHistory").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOUNewCreditDayUpdateHistoryResult> _rtnList = __info.GetIOUNewCreditDayUpdateHistory(rt.pAgentCodeIn, rt.pFDate, rt.pTDate, rt.pDirectCreditAcc, rt.pChangedPromoDay).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDContactNotesTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDContactNotes").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDContactNotesResult> _rtnList = __info.GetRptMDContactNotes(rt.pCompNo.ToString(), rt.pCageCodeIn, rt.pFromDate, rt.pToDate, rt.pLineGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDKPITest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDKPI").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDKPIResult> _rtnList = __info.GetRptMDKPI(rt.pUsrRid, rt.pYearMth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMDManageKpi_ByTarget()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDManageKpi_ByTarget").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDKPI_ByTargetResult> _rtnList = __info.GetMDManageKpi_ByTarget(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMDManageKpiTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDManageKpi").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDKPI_ManageResult> _rtnList = __info.GetMDManageKpi(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMDManageKpi_ByTeamTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDManageKpi_ByTeam").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDKPI_ByTeamResult> _rtnList = __info.GetMDManageKpi_ByTeam(rt.pYearMth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTeamMemberList_MarketingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDManageKpi_ByTeam").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTeamMemberList_MarketingResult> _rtnList = __info.GetTeamMemberList_Marketing(JsonConvert.DeserializeObject<GetTeamMemberList_MarketingRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTeamListByUsrIdTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTeamListByUsrId").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTeamListByUsrIdResult> _rtnList = __info.GetTeamListByUsrId(JsonConvert.DeserializeObject<GetTeamListByUsrIdRt>(_t.wInputJson), ref _rtnMsg).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentTypeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentType").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentTypeResult> _rtnList = __info.GetRptAgentType(rt.pAgentCodeIn, rt.pYear, rt.pMonth, rt.pNumOfMonth).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptPointTransferTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptPointTransfer").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptPointTransferResult> _rtnList = __info.GetRptPointTransfer(rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pLocationGrp).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettleTranRewardsSummary_ReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranRewardsSummary_Report").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranRewardsSummary_ReportResult> _rtnList = __info.GetSettleTranRewardsSummary_Report(rt.pYearMth, rt.pAgentCodeIn, rt.pTryRunMode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetRptAgentMDContactNoteResultTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentMDContactNote").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentMDContactNoteResult> _rtnList = __info.GetRptAgentMDContactNote(rt.pYearMth, Convert.ToInt64(rt.pPrevpDeptRIDiew), rt.pTeamRID.GetValueOrDefault(), rt.pIsValid).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMaxRollingKeyTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMaxRollingKey").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMaxRollingKeyResult> _rtnList = __info.GetRptMaxRollingKey(rt.pFromDT, rt.pToDT, rt.pAgentCodeIn, rt.pLineGrp, rt.pIsMDOnly, rt.pCapitalAmt, rt.pRollSource).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        //        [Test()]
        //        public void GetSettleInstantRptHeaderV3Test()
        //        {
        //            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptHeaderV3").ToList();

        //            foreach (TestCaseModel _t in _tcl)
        //            {
        //                string _rtnMsg = "";
        //                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //                Stopwatch _sw = Stopwatch.StartNew();
        //                List<SetSettleInstantV3Result> _rtnList = __info.GetSettleInstantRptHeaderV3(rt.pCompNo, rt.pCageCodeIn, rt.pDate, rt.pShift, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pMode, rt.pSettleTranNo, rt.pUpdBy,
        //rt.pDeductExpOpt, rt.pInstantCardCodeIn, rt.pLocationGrp, rt.pGlobalPointFxRate, rt.pCustomerRid, rt.pAuthBy, rt.pCounter, rt.pRemark,
        //rt.pSettleType, rt.pHavePoint, rt.pCurrLst, rt.pCommLst, rt.pGuid).ToList();

        //                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //            }

        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }

        //        [Test()]
        //        public void GetSettleInstantRptDetailV3Test()
        //        {
        //            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleInstantRptDetailV3").ToList();

        //            foreach (TestCaseModel _t in _tcl)
        //            {
        //                string _rtnMsg = "";
        //                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
        //                Stopwatch _sw = Stopwatch.StartNew();
        //                List<SetSettleInstantV3Result> _rtnList = __info.GetSettleInstantRptDetailV3(rt.pCompNo, rt.pCageCodeIn, rt.pDate, rt.pShift, rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, rt.pMode, rt.pSettleTranNo, rt.pUpdBy,
        //rt.pDeductExpOpt, rt.pInstantCardCodeIn, rt.pLocationGrp, rt.pGlobalPointFxRate, rt.pCustomerRid, rt.pAuthBy, rt.pCounter, rt.pRemark,
        //rt.pSettleType, rt.pHavePoint, rt.pCurrLst, rt.pCommLst, rt.pGuid).ToList();

        //                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //            }

        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }

        [Test()]
        public void GetEAgentMDLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "", _isAgent = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEAgentMDLstResult> _rtnList = __info.GetEAgentMDLst(rt.pRefNo, rt.pAgentCodeIn, rt.pTeamRID.GetValueOrDefault(), rt.pUsrRid.GetValueOrDefault(), rt.pIDNo, _isAgent).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetEAgentMDCompInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDCompInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEAgentMDCompInfoResult> _rtnList = __info.GetEAgentMDCompInfo(rt.pRefID).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetEAgentMDInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEAgentMDInfoResult> _rtnList = __info.GetEAgentMDInfo(rt.pRefID, rt.pAgentCodeIn, rt.pIDNo).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetEAgentMDOtherInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEAgentMDOtherInfo").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEAgentMDOtherInfoResult> _rtnList = __info.GetEAgentMDOtherInfo(rt.pRefID).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentMDTelTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMDTel").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentMDTelResult> _rtnList = __info.GetAgentMDTel(rt.pRefID, rt.pType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTeamList_BaseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTeamList_Base").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTeamList_BaseResult> _rtnList = __info.GetTeamList_Base(rt.pTeamName, rt.pDeptRID, rt.pDeptCode, rt.pLineGrp, rt.pStatus).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptCompWinLossRollingTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptCompWinLossRollingTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptCompWinLossRollingTranResult> _rtnList = __info.GetRptCompWinLossRollingTran(rt.pLocation, rt.pCompNo.GetValueOrDefault(), rt.pCageCodeIn, rt.pYearMth, rt.pCurrCode).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetRptPlaceDtlChangeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptPlaceDtlChange").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptPlaceDtlChangeResult> _rtnList = __info.GetRptPlaceDtlChange(rt.pLocation, rt.pLocationGrp, rt.pCompNo.GetValueOrDefault(), rt.pFromDate, rt.pToDate, rt.pAgentCodeIn, rt.pUsrID.ToString(), rt.pUsrCName, Convert.ToChar(rt.pStatus), rt.pCageCodeIn, rt.pLineGrp, rt.pPlayType, rt.pChipType).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //ReportInfo.cs
        [Test()]
        public void GetRptMDAgentFollowMovementDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDAgentFollowMovementDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";

                string pOutExportPDFVersion = "";
                DateTime? pOutExportPDFDate = null;
                string pOutExportPDFByCName = "";



                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDAgentFollowMovementDtlResult> _rtnList = __info.GetRptMDAgentFollowMovementDtl(rt.pAgentFollowMovementRid, rt.pExportPDFBy, rt.pLineGrp, ref pOutExportPDFVersion, ref pOutExportPDFDate, ref pOutExportPDFByCName).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIsEnableCompGroupRollingShareTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIsEnableCompGroupRollingShare").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";



                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtnList = __info.GetIsEnableCompGroupRollingShare();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccountingIncomeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingIncome").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";



                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAccountingIncomeResult> _rtnList = __info.GetRptAccountingIncome(rt.pLocationGrp, rt.pGroup, rt.pYearMth, Convert.ToChar(rt.pStatus)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }



        [Test()]
        public void GetRptAccountingIncomeItemTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingIncomeItem").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";



                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAccountingIncomeItemResult> _rtnList = __info.GetRptAccountingIncomeItem(rt.pLocationGrp, rt.pGroup, rt.pYearMth, Convert.ToChar(rt.pStatus)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccountingMiscTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingMisc").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";



                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAccountingMiscResult> _rtnList = __info.GetRptAccountingMisc(rt.pLocationGrp, rt.pGroup, rt.pYearMth, Convert.ToChar(rt.pStatus)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAccountingMiscItemTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAccountingMiscItem").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";

                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAccountingMiscItemResult> _rtnList = __info.GetRptAccountingMiscItem(rt.pLocationGrp, rt.pGroup, rt.pYearMth, Convert.ToChar(rt.pStatus)).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptReturnMCommTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptReturnMComm").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptReturnMCommResult> _rtnList = __info.GetRptReturnMComm(rt.pYearMth, rt.pLineGrp, rt.pYearMth).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentFollowHistoryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentFollowHistory").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentFollowHistoryResult> _rtnList = __info.GetRptAgentFollowHistory(rt.pAgentCodeIn, rt.pYearMth).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDContactTranList()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDContactTranList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDContactTranListResult> _rtnList = __info.GetRptMDContactTranList(rt.pUsrID ?? 0, rt.pYearMth, rt.pLineGrp, rt.pRole, rt.pTeamRID ?? 0).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDWinLossMthDtl_ByYear()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDWinLossMthDtl_ByYear").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDWinLossMthDtl_ByYearResult> _rtnList = __info.GetRptMDWinLossMthDtl_ByYear(rt.pAgentCodeIn, rt.pShowSubLevel, rt.pLocation, rt.pYear).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptMDGift()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptMDGift").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptMDGiftResult> _rtnList = __info.GetRptMDGift(rt.pAgentCodeIn).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMDWinLossAgentMthBal()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDWinLossAgentMthBal").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDWinLossAgentMthBalResult> _rtnList = __info.GetMDWinLossAgentMthBal(rt.pYear, rt.pAgentCodeIn, rt.pLineGrp).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMDAssetByCurrCode()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAssetByCurrCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAssetByCurrCodeResult> _rtnList = __info.GetMDAssetByCurrCode(rt.pAgentCodeIn, rt.pYear, rt.pMonth).ToList();
                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptAgentSpecialCreateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptAgentSpecialCreate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptAgentSpecialCreateResult> _rtnList = __info.GetRptAgentSpecialCreate(rt.pAgentCodeIn, rt.pFromDate, rt.pToDate).ToList();

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

    }
}