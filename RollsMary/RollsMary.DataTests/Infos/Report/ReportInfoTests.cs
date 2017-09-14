using NUnit.Framework;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
namespace RollsMary.Data.Infos.Tests {
    [TestFixture()]
    public class ReportInfoTests {

        private List<TestCaseModel> __testCaseList = null;
        private ReportInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "Report");
            }

            if (__info == null)
                __info = new ReportInfo();
        }


        [Test()]
        public void GetMthEndInfo_SHRTest() {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndInfo_SHR").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<spqGetMthEndInfo_SHRResult> _rtnList = __info.GetMthEndInfo_SHR(JsonConvert.DeserializeObject<GetMthEndInfo_SHRRt>(_t.wInputJson), ref _rtnMsg);

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMthEndInfo_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleItemSetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateCapitalByMonthlyTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateCapitalByMonthlyTableTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_RptOpeCapitalByMonthlyTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetSettlePeriodByYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptBPlayConfirmSheetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptBPlayWinLossCustTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptChipTran2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptChipTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptChipTranSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCounterBalAuditTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCounterBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFBPlayConfirmSheetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptForeignWinLossCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptForeignWinLossCustTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptHotelRoomReservedTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptIOUTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptJ11J12Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMonthlyInterestTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateExternalListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateWinLossCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateWinLossCompTableTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_RptOpeWinLossCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateWinLossCustTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_RptOpeWinLossCustTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptRoveTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptSettleInstantLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptSMSTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptSuggestTranStatisticsTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSpecialMarkerListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSpecialMarkerReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSpecialMarkerTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptBusinessRollingHeaderTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptBusinessRollingSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTopVIPRollTreeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVIPInOutTimeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVIPUsageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetChipCapitalTranByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVwExpTranByAgentCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetWinLossTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCounterRollInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCounterBalRollInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVwIOUTranByCageByFilterTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetHotelRoomDetailsByRowIdTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCountryForReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCountryListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptUsrByIdTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptComplexTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptDetailComplexTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlFxRateComplexTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtl_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetBFPointSummary_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlCount_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranSummary_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByAgentCodeIn_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndFxRateByYearMth_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranSumLastSixMth_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndAgentRanking_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranLstByAgentAndYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptHeader_ComplexDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptDetail_ComplexDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetBPlayCommissionDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranInstantDtlSum_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void IsManilaLocationGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptExpensePromotionTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCreditControlLabelTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCreditControl_SummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentTreeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummary_AllIOUTraceTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetForeignGameSiteTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlAgentListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlAgentContactHistoryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlAgentContactPersonTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlAgentIOUOutstandingTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlAgentDocumentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlAgentIOUReturnTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptForeignRolling_V2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptRollingShareTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptTranslatedCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlSumByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentSummaryCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentCreditPresetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptComplexDtlSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetFoodDrinkBalSummaryForReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlSumPointExpDtl_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndBPointExp_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlSumDeduct_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptStoreTypeTranLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void OPDB_GetReportOperateCompOptLst_REPORTTest() {
            Assert.Fail();
        }

        [Test()]
        public void IsOperateNewDbFlowTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompNameList_ByCompNoListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCageNameList_ByCageNoListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetLookUpLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetLookUpTranslatedByCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRoveListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRoveDtlListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummary_ForAgentDataRptTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentYearMonthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentDataTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditTran_ForAgentDataRptTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCompNameByLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptGroupMarkerTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCalAgentTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMDBusinessAssitTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetBPlaySettleItemSetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSalaryPDF_ByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetParamListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetReportListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetReportGrpListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptLookUpListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCurrencyListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCurrencyCNameTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCurrencyCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetArrayCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCagesStrResultTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCagesStrByLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCagesStrTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCaggeStrForAllTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCageStrByCageCodeInByLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCompaniesStrTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCompaniesStrForAllTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCompaniesStrByCompNoByLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCompaniesStrTest1() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnCompaniesStrByLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetArrayCompanysTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAllCompanyNameTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCompanyListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCompanyListTest1() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompanyTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCageListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptSysTableTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptSysTableFirstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSysValueByItemCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentListTest1() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnLocationNameTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnLocationGrpCNameTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnAgentCNameTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMainCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptForeignWinLossCustListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptBPlayWinLossCustListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentLockListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptvwBonusGiftListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptvwBonusPointsLogListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOperateExternalPeriodListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptRemittanceTranListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptVwAgentRoveTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUserEnquiryLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetIOUPenaltySettleTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFreezePenaltySettleTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFollowerTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptTableFollowerTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetRptFollowerTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptPlaceNotifyTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSpecialIOUPenalty_DtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMUsrByIdTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVwUsrCNameTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptVwExpTranListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFnLevelListWithFilterListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCustStayInfoListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRemoteOperationListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptRemoteOpListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptERollTranListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditControlReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCalcChipTranInterestTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMCompanyLocationCNameByLocationGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptExpTranByFilterTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVwExpTranAgentCodeInByFilterTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMSettlePeriodMaxYearMonthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptPlaceCustTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptVwCustWinLossTranDisplayTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollingSumDailyTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFBPlayWinLossCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetChipTranAmtByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCounterBalV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void SetCounterBalV3Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetCounterRollInfoV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCounterBalV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCounterBalRollInfoV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleInstantRptHeaderTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleInstantRptHeaderV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleInstantRptTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleInstantRptV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleInstantRptDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleInstantRptDetailV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetCurrCodeLocationGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetLocationGrpByCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetNewAgentCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void Get20ERollTranDtl_reportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetExpenseBF_SumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMOperateCompListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCNameByGetMOperateCompListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptChipTranDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollEnq_GrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollEnqTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgWLByGreatThanAmtTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMthEndExpense2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMthEndExpenseTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMthEndExpenseDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndExpenseDtl_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptHeader_V2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptDetail_V2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlFxRateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetChipCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCounterChipCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetWrittenLangByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCompWinLossTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCompWinLossTran_RollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCurrShiftYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVwCustWinLossTranByCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetPlaceExcludeLineGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCheckMthEndCommBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptOutstandingCommTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCounterBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCreditTranReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCreditIsDirectAccExpireTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentExpenseWithoutRollingListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentFirstCheckInInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentLevelInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentNegativeStoreTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentLeveListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgWLYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetBFControlLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRM30ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetExpenseBFTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetFoodDrinkBFTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMembershipComplexTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetHaveStoreChipNotRollingByHourTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptIOUPenalty_DtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetIOUPenaltyStatusTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptFreezePenaltyStatusTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetIOUWarnListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMarkerListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMakrerListTran2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetMarkerReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMarkerReturnTypeListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMarkerTran2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetMarker_ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthAccTypeUpDnTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMthEndRptHeaderTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollChkSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollingListDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollingListDtlV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollingSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptRollRatioEnqTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAccAppFormTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetDocumentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetDocumentByRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetDocumentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMthEndExpenseSumTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentCardCreditAmtTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAccQueFormTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptExpTranDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCreditControlDailyFollowTipsTest() {
            Assert.Fail();
        }

        [Test()]
        public void Add_ErrorLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAccQueFormByDateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptIOUPenaltySetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptEMIDepositWithdrawTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptForeignWinLossCustListV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetTargetRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAccountingSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetNumOfCustomersTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAccountingSummaryDailyAmtTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAccountingSummaryMonthAmtTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMDWinLossInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCredit_AgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetDocumentByCategoryTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMDWinLossMthDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMDBusinessInfoResultTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptMDBusinessAmtResultTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptBPlaySHRSettleDrinkInOutResultTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptAgentTypeLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRptCustomerConfirmedTelebetTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetShiftUserLstTest() {
            Assert.Fail();
        }
    }
}