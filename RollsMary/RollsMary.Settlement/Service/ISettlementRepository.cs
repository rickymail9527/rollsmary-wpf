using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Settlement.Service {
    public interface ISettlementRepository {


        Task<GetChipRp> GetChip(GetChipRt pRt);

        Task<GetRollTypeRp> GetRollType(GetRollTypeRt pRt);

        Task<GetSettleItemSetRp> GetSettleItemSet(GetSettleItemSetRt pRt);
        Task<GetSettleItemSetOtherRp> GetSettleItemSetOther(GetSettleItemSetOtherRt pRt);
        Task<GetSettleItemSetOther_ByRowIDRp> GetSettleItemSetOther_ByRowID(long RowID);
        Task<SetProcessSettleItemDrinkSetRp> SetProcessSettleItemDrinkSet(SetProcessSettleItemDrinkSetRt pRt);

        Task<SetSettleItemSetRp> SetSettleItemSet(SetSettleItemSetRt pRt);

        Task<GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp> GetSpecificCommissionApplicationAgentAndAgentFollowDetail(GetSpecificCommissionApplicationAgentAndAgentFollowDetailRt pRt);

        Task<GetAgentByCodeRp> GetAgentByCode(GetAgentByCodeRt pRt);

        Task<GetAgentByCodeWithStatusRp> GetAgentByCodeWithStatus(GetAgentByCodeWithStatusRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetActiveRptRp> GetActiveReport(string pToken);

        Task<GetGroupMarkerSettleRp> GetGroupMarkerSettle(GetGroupMarkerSettleRt pRt);
        Task<GetGroupMarkerSettleDtlRp> GetGroupMarkerSettleDtl(GetGroupMarkerSettleRt pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);

        //Task<GetIOUPenaltyRp> GetIOUPenalty(GetIOUPenaltyRt pRt);

        Task<GetIOUPenaltyListRp> GetIOUPenaltyList(GetIOUPenaltyListRt pRt);

        Task<GetIOUPenaltyRtnListRp> GetIOUPenaltyRtnList(GetIOUPenaltyRtnListRt pRt);

        Task<GetIOUPenalty_ByRowIDRp> GetIOUPenalty_ByRowID(long rowid);

        Task<GetIOUPenaltyRtnRp> GetIOUPenaltyRtn(long pPenaltyRID);

        Task<GetIOUPenaltyDailyDtlRp> GetIOUPenaltyDailyDtl(string pAgentCodeIn, string pRefNo, string pYearMth, long? pPenaltyRID, string pMType);

        Task<GetIOUTran_ByRefNoRp> GetIOUTran_ByRefNo(string pRefNo);

        Task<GetSpecialIOUTran_ByRefNoTypeRp> GetSpecialIOUTran_ByRefNoType(string pRefNo, string pType);

        Task<SetProcessIOUPenaltyRp> SetProcessIOUPenalty(GetIOUPenalty_ByRowIDResult pData, List<GetIOUPenaltyDailyDtlResult> pDataDtl, ActionType pActionType);

        Task<decimal?> GetIOUPenaltyOutstanding(int pCompNo, string pAgentCodeIn, string pCurrCode);

        Task<GetSettleItemDrinkSetLstRp> GetSettleItemDrinkSetLstAsync(GetSettleItemDrinkSetLstRt pRt);

        GetSettleItemDrinkSetLstRp GetSettleItemDrinkSetLst(GetSettleItemDrinkSetLstRt pRt);

        Task<GetSettleItemDrinkSetRp> GetSettleItemDrinkSet(GetSettleItemDrinkSetRt pRt);

        Task<string> SetSettleItemDrinkSet(SetSettleItemDrinkSetRt pRt);

        Task<GetIOUPenaltySetListRp> GetIOUPenaltySetList(GetIOUPenaltySetListRt pRt);

        Task<GetBFTranRp> GetBFTran(GetBFTranRt pRt);

        Task<GetBFTran_ByRowIDRp> GetBFTran_ByRowId(long RowID);

        Task<GetBFTranRtn_ByBFRIDRp> GetBFTranRtn_ByBFRID(long RowID);

        Task<GetBFTranOutStandingRp> GetBFTranOutStanding(int pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode, string pPointType);

        Task<string> SetBFTran(List<GetBFTran_ByRowIDResult> pSetBFTranData, char pActionType);

        Task<string> SetIOUPenalyteSet(SetIOUPenalyteSetRt pRt);

        Task<string> UpdIOU_CreditDay_Rate(UpdIOU_CreditDay_RateRt pRt);

        Task<GetRollingAgentForMonthlyAdjustRp> GetRollingAgentForMonthlyAdjust(GetRollingAgentForMonthlyAdjustRt pRt);

        Task<string> SetProcessRollingAgentForMonthlyAdjust(List<GetRollingAgentForMonthlyAdjustResult> pData, char pActionType);

        Task<SettleInstantSetRp> GetSettleInstantSet(string pSettleType, string pItemCode);

        Task<GetSettleInstantPointExpenseRp> GetSettleInstantPointExpense(GetSettleInstantPointExpenseRt pRt);
        Task<GetSettleInstantPointExpense_ByTranNoRp> GetSettleInstantPointExpense_ByTranNo(GetSettleInstantPointExpense_ByTranNoRt pRt);

        /// <summary>
        /// Only Update
        /// </summary>
        /// <param name="Data"></param>
        /// <returns></returns>
        Task<SettleInstantSetRp> SetSettleInstantSet(List<GetSettleInstantSetResult> pData);

        Task<GetCompRateByLineGrpRp> GetCompRateByLineGrp(GetCompRateByLineGrpRt pRt);

        Task<GetSettleTranRp> GetSettleTran(GetSettleTranRt pRt);

        Task<GetCommissionSummaryRp> GetCommissionSummary(GetCommissionSummaryRt pRt);

        Task<GetSettleTranDtlSumRp> GetSettleTranDtlSum(GetSettleTranDtlSumRt pRt);

        Task<GetSettleLocationPeriodRp> GetSettleLocationPeriod(string pUserLineGrp, string pLocationGrp);

        Task<GetCommissionCardRp> GetCommissionCard(string pYearMth);

        Task<GetAgentSummary_IOUStatusRp> GetAgentSummary_IOUStatus(string pAgentCodeIn, string pShow2ndShareIOU);

        Task<string> UpdateMSYSValueByRowID(string pLocationGrp, long pRowId, string pValue);

        Task<SetBaseRp> UpdateCustomerForSettleTranInstant(List<SetSettleInstantResult> pData);

        Task<string> SetGroupMarkerSettle(SetGroupMarkerSettleRt pRt);

        Task<string> SetGenGroupMarkerSettle(SetGenGroupMarkerSettleRt pRt);

        Task<string> SetProcessSettleTran(GetSettleTranResult pData);

        Task<string> SetSettleTran(List<GetSettleTranResult> pData, char pActionType);

        Task<int?> GetMthEndPeriod(string pLineGrp);

        Task<string> WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt);

        Task<GetSettlementCurrListRp> GetSettlementCurrList(GetSettlementCurrListRt pRt);

        Task<GetSettlementCurrLstRp> GetSettlementCurrLst(GetSettlementCurrLstRt pRt);

        Task<bool> CheckSettleItemFinish(CheckSettleItemFinishRt pRt);

        Task<GetMthEndServiceLogRp> GetMthEndServiceLog(GetMthEndServiceLogRt pRt);

        Task<GetMthEndInfoRp> GetMthEndInfo(GetMthEndInfoRt pRt);

        Task<string[]> GetMthEndRecCount(GetMthEndRecCountRt pRt);

        Task<string> spzDelMthEndInfo(spzDelMthEndInfoRt pRt);

        Task<GetSettleInstantInfoRp> GetSettleInstantInfo(GetSettleInstantInfoRt pRt);

        Task<GetCustomerForSTRp> GetCustomerForST(GetCustomerForSTRt pRt);

        Task<GetSettleTranInstantBySettleTranNoRp> GetSettleTranInstantBySettleTranNo(GetSettleTranInstantBySettleTranNoRt pRt);

        Task<GetSettleTranInstantRp> GetSettleTranInstant(GetSettleTranInstantRt pRt);

        Task<SetUpdateCustomerForSettleTranInstantRp> SetUpdateCustomerForSettleTranInstant(SetUpdateCustomerForSettleTranInstantRt pRt);

        Task<GetShiftAuthHasRightRp> GetShiftAuthHasRight(GetShiftAuthHasRighRt pRt);

        Task<GetAgentCommByDrinkGrpRp> GetAgentCommByDrinkGrp(GetAgentCommByDrinkGrpRt pRt);

        Task<GetCustomerByAgentCodeInRp> GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt);

        Task<GetSMSSentSuccessfulRp> GetSMSSentSuccessful(GetSMSSentSuccessfulRt pRt);

        Task<GetSettleInstantSetManilaRp> GetSettleInstantSetManila(GetSettleInstantSetManilaRt pRt);

        Task<GetSettlePeriodListRp> GetSettlePeriodList(GetSettlePeriodListRt pRt);

        Task<GetCalcChipTranInterestRp> GetCalcChipTranInterest(GetCalcChipTranInterestRt pRt);

        Task<GetChipIntTmpBatchNoRp> GetChipIntTmpBatchNo(GetChipIntTmpBatchNoRt pRt);

        Task<CountRp> GetChipIntTmpCount(string pYear, string pMonth, string pLineGrp);

        Task<CountRp> GetChipTranForInterestCount(string pYearMth, string pLineGrp, string pLocationGrp);

        Task<CountRp> GetChipTranForChkDuplicateRunInterestCount(string pYearMth, string pLineGrp, string pLocationGrp, string pBatchNo);

        Task<GetChipTranForInterestRp> GetChipTranForInterest(string pYearMth, string pLineGrp, string pLocationGrp);

        Task<GetInterestRateRp> GetInterestRate(string pUserLineGrp);

        Task<GetChipTranInterestRp> GetChipTranInterest(string pYearMth, string pUserLineGrp);

        Task<GetAgentByCodeInRp> GetAgentByCodeIn(GetAgentByCodeInRt pRt);

        Task<GetBonusPointsRp> GetBonusPoints(GetBonusPointsRt pRt);

        Task<GetBonusPoints_ByRowIDRp> GetBonusPoints_ByRowID(long RowID);

        Task<SetBaseRp> SetBonusPoints(System.Collections.Generic.List<GetBonusPoints_ByRowIDResult> pData, char pActionType);

        Task<GetBonusPointsLogRp> GetBonusPointsLog(GetBonusPointsLogRt pRt);

        Task<SetBaseRp> SetBonusPointsLog(SetBonusPointsLogRt pRt);

        Task<OnlyMsgRp> GenBonusPoints(GenBonusPointsRt pRt);

        Task<SetUpdateInstantConfirmPrintOutRp> SetUpdateInstantConfirmPrintOut(SetUpdateInstantConfirmPrintOutRt pRt);

        Task<spqGetSettleInstantInfoRp> spqGetSettleInstantInfo(spqGetSettleInstantInfoRt pRt);

        Task<GetSettleInstantPrintOutRp> GetSettleInstantPrintOut(GetSettleInstantPrintOutRt pRt);

        Task<SetSettleInstantRp> SetSettleInstant(SetSettleInstantRt pRt);

        Task<SetSettleInstantV2Rp> SetSettleInstantV2(SetSettleInstantV2Rt pRt);

        Task<GetSettleInstantRollingRp> GetSettleInstantRolling(GetSettleInstantRollingRt pRt);

        Task<GetSettleInstantRollingV2Rp> GetSettleInstantRollingV2(GetSettleInstantRollingV2Rt pRt);

        GetSettleInstantRollingDtlRp GetSettleInstantRollingDtl(GetSettleInstantRollingDtlRt pRt);

        Task<GetComplexCommSummaryRp> GetComplexCommSummary(GetComplexCommSummaryRt pRt);


        Task<GeteSettleTranAdditionalFeeRp> GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt);

        Task<SetProcesseSettleTranAdditionalFeeRp> SetProcesseSettleTranAdditionalFee(SetProcesseSettleTranAdditionalFeeRt pRt);

        Task<GetSettleTranComplexRp> GetSettleTranComplexLst(GetSettleTranComplexRt pRt);

        Task<GetSettleTranMgmDtlRp> GetSettleTranMgmDtlAsync(GetSettleTranMgmDtlRt pRt);

        Task<GetInstantCardRp> GetDefaultInstantCardByAgentCodeInAsync(GetInstantCardRt pRt);

        Task<SetSettleTranComplexRp> SetSettleTranPaidAsync(SetSettleTranPaidRt pRt);

        Task<GetSettleTranByGuidRp> GetSettleTranByGuid(GetSettleTranByGuidRt pRt);

        Task<SetPenaltyCentreRp> SetPenaltyCentre(GetIOUPenalty_ByRowIDResult pData, List<GetIOUPenaltyDailyDtlResult> pDataDtl, ActionType pActionType, long pUpdBy, long pAuthBy);

        Task<GetMthEndFxRateRp> GetMthEndFxRate(GetMthEndFxRateRt pRt);

        SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt);

        SetSettleTranAdminModeRp SetSettleTranAdminMode(SetSettleTranAdminModeRt pRt);

        Task<GetOutstandingBFPointListByAgent_SettlementRp> GetOutstandingBFPointListByAgent_Settlement(GetOutstandingBFPointListByAgent_SettlementRt pRt);

        Task<GetIOUTran_RemainRp> GetIOUTran_Remain(GetIOUTran_RemainRt pRt);

        Task<GetBFTranTransfer_ByRowIDRp> GetBFTranTransfer_ByRowID(long RowID);

        Task<GetBFTran_ByGuidRp> GetBFTran_ByGuid(string pGuid);

        Task<OnlyMsgRp> SetProcessBFTranTransfer(List<GetBFTranTransfer_ByRowIDResult> pSetBFTranData, char pActionType);

        Task<GetBFTranTransferLstRp> GetBFTranTransferLst(GetBFTranTransferLstRt pRt);

        Task<SetAdditionalFeeExpTranRp> SetAdditionalFeeExpTran(SetAdditionalFeeExpTranRt pRt);

        Task<GetBFTranLstRp> GetBFTranLst(GetBFTranLstRt pRt);

        Task<GetSettleTranExpenseRp> GetSettleTranExpense(GetSettleTranExpenseRt pRt);

        Task<SetGroupMarkerTradeRp> SetGroupMarkerTrade(SetGroupMarkerTradeRt pRt);

        Task<GetChip_ByLocationRp> GetChip_ByLocation(GetChip_ByLocationRt pRt);

        Task<OnlyMsgRp> SetSettleItemSet_Special(SetSettleItemSet_SpecialRt pRt);

        Task<GetEasyBetMthEndInfoRp> GetEasyBetMthEndInfo(GetEasyBetMthEndInfoRt pRt);

        Task<string> SetEasyBetMthEndSettle(SetEasyBetMthEndSettleRt pRt);

        Task<GetServiceLogRp> GetServiceLog(GetServiceLogRt pRt);

        Task<GetSettleInstantCardSetLstRp> GetSettleInstantCardSetLst(GetSettleInstantCardSetLstRt pRt);

        Task<OnlyMsgRp> SetSettleInstantCardSet(SetSettleInstantCardSetRt pRt);

        Task<OnlyMsgRp> SetSettleInstantCardSetProcess(SetSettleInstantCardSetProcessRt pRt);

        Task<GetSettleInstantCommSetLstRp> GetSettleInstantCommSetLst(GetSettleInstantCommSetLstRt pRt);

        Task<OnlyMsgRp> SetSettleInstantCommSet(SetSettleInstantCommSetRt pRt);

        Task<OnlyMsgRp> SetSettleInstantCommSetProcess(SetSettleInstantCommSetProcessRt pRt);

        Task<GetSettleInstantCardSetLst_ByAgentRp> GetSettleInstantCardSetLst_ByAgent(GetSettleInstantCardSetLst_ByAgentRt pRt);

        Task<GetSettleInstantRollingV3Rp> GetSettleInstantRollingV3(GetSettleInstantRollingV3Rt pRt);

        Task<GetSettleInstantRollingV3_ByTranNoRp> GetSettleInstantRollingV3_ByTranNo(GetSettleInstantRollingV3_ByTranNoRt pRt);

        Task<SetSettleInstantV3Rp> SetSettleInstantV3(SetSettleInstantV3Rt pRt);

        Task<SetSettleInstantV3_ByTranNoRp> SetSettleInstantV3_ByTranNo(SetSettleInstantV3_ByTranNoRt pRt);

        GetChip_ByCompNoRp GetChip_ByCompNo(GetChip_ByCompNoRt pRt);

        Task<GetOutLineSettleItemSetRp> GetOutLineSettleItemSet(GetOutLineSettleItemSetRt pRt);

        Task<GetSettleTranComplex_HKDRp> GetSettleTranComplexLst_HKD(GetSettleTranComplexRt pRt);

        Task<GetSettleInstant_ChipTranGuidRp> GetSettleInstant_ChipTranGuid(GetSettleInstant_ChipTranGuidRt pRt);


        //#OP55920 GetAgentWynnPointSpecialSetLst
        Task<GetAgentWynnPointSpecialSetLstRp> GetAgentWynnPointSpecialSetLst(GetAgentWynnPointSpecialSetLstRt pRt);

        Task<GetAgentWynnPointSpecialSetByRowIDRp> GetAgentWynnPointSpecialSetByRowIDRp(GetAgentWynnPointSpecialSetByRowIDRt pRt);

        Task<SetProcessAgentWynnPointSpecialSetRp> SetProcessAgentWynnPointSpecialSetRp(List<GetAgentWynnPointSpecialSetByRowIDResult> pDate, char pReturnResultSet);

        Task<GetWynnPointByAgentRp> GetWynnPointByAgent(GetWynnPointByAgentRt pRt);

    }
}
