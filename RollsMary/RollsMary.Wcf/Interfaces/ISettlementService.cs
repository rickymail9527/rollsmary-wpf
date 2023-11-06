using RollsMary.Data.RequestModels.Settlement;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Settlement;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface ISettlementService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChip")]
        GetChipRp GetChip(GetChipRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollType")]
        GetRollTypeRp GetRollType(GetRollTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleItemSet")]
        GetSettleItemSetRp GetSettleItemSet(GetSettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleItemSet")]
        SetSettleItemSetRp SetSettleItemSet(SetSettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecificCommissionApplicationAgentAndAgentFollowDetail")]
        GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp GetSpecificCommissionApplicationAgentAndAgentFollowDetail(GetSpecificCommissionApplicationAgentAndAgentFollowDetailRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCode")]
        GetAgentByCodeRp GetAgentByCode(GetAgentByCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCodeWithStatus")]
        GetAgentByCodeWithStatusRp GetAgentByCodeWithStatus(GetAgentByCodeWithStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        RollsMary.Wcf.ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActiveRpt")]
        RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenalty")]
        //GetIOUPenaltyRp GetIOUPenalty(GetIOUPenaltyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltyList")]
        GetIOUPenaltyListRp GetIOUPenaltyList(GetIOUPenaltyListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltyRtnList")]
        GetIOUPenaltyRtnListRp GetIOUPenaltyRtnList(GetIOUPenaltyRtnListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenalty_ByRowID")]
        GetIOUPenalty_ByRowIDRp GetIOUPenalty_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltyRtn")]
        GetIOUPenaltyRtnRp GetIOUPenaltyRtn(GetIOUPenaltyRtnRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltyDailyDtl")]
        GetIOUPenaltyDailyDtlRp GetIOUPenaltyDailyDtl(GetIOUPenaltyDailyDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_ByRefNo")]
        GetIOUTran_ByRefNoRp GetIOUTran_ByRefNo(GetIOUTran_ByRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTran_ByRefNoType")]
        GetSpecialIOUTran_ByRefNoTypeRp GetSpecialIOUTran_ByRefNoType(GetSpecialIOUTran_ByRefNoTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSettleItemDrinkSet")]
        SetProcessSettleItemDrinkSetRp SetProcessSettleItemDrinkSet(SetProcessSettleItemDrinkSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessIOUPenalty")]
        SetProcessIOUPenaltyRp SetProcessIOUPenalty(SetProcessIOUPenaltyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleItemDrinkSetLst")]
        GetSettleItemDrinkSetLstRp GetSettleItemDrinkSetLst(GetSettleItemDrinkSetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleItemDrinkSet")]
        GetSettleItemDrinkSetRp GetSettleItemDrinkSet(GetSettleItemDrinkSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessIOUPenalty")]
        string SetSettleItemDrinkSet(SetSettleItemDrinkSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltyOutstanding")]
        decimal? GetIOUPenaltyOutstanding(GetIOUPenaltyOutstandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleItemSetOther")]
        GetSettleItemSetOtherRp GetSettleItemSetOther(GetSettleItemSetOtherRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleItemSetOther_ByRowID")]
        GetSettleItemSetOther_ByRowIDRp GetSettleItemSetOther_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleItemSetOther")]
        string SetSettleItemSetOther(SetSettleItemSetOtherRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltySetList")]
        GetIOUPenaltySetListRp GetIOUPenaltySetList(GetIOUPenaltySetListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTran")]
        GetBFTranRp GetBFTran(GetBFTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTran_ByRowId")]
        GetBFTran_ByRowIDRp GetBFTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranRtn_ByBFRID")]
        GetBFTranRtn_ByBFRIDRp GetBFTranRtn_ByBFRID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranOutStanding")]
        GetBFTranOutStandingRp GetBFTranOutStanding(GetBFTranOutStandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBFTran")]
        string SetBFTran(SetBFTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAdditionalFeeExpTran")]
        SetAdditionalFeeExpTranRp SetAdditionalFeeExpTran(SetAdditionalFeeExpTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIOUPenalyteSet")]
        string SetIOUPenalyteSet(SetIOUPenalyteSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdIOU_CreditDay_Rate")]
        string UpdIOU_CreditDay_Rate(UpdIOU_CreditDay_RateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingAgentForMonthlyAdjust")]
        GetRollingAgentForMonthlyAdjustRp GetRollingAgentForMonthlyAdjust(GetRollingAgentForMonthlyAdjustRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessRollingAgentForMonthlyAdjust")]
        string SetProcessRollingAgentForMonthlyAdjust(SetProcessRollingAgentForMonthlyAdjustRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantSet")]
        SettleInstantSetRp GetSettleInstantSet(GetSettleInstantSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantSet")]
        SettleInstantSetRp SetSettleInstantSet(SetSettleInstantSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantPointExpense")]
        GetSettleInstantPointExpenseRp GetSettleInstantPointExpense(GetSettleInstantPointExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantPointExpense_ByTranNo")]
        GetSettleInstantPointExpense_ByTranNoRp GetSettleInstantPointExpense_ByTranNo(GetSettleInstantPointExpense_ByTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompRateByLineGrp")]
        GetCompRateByLineGrpRp GetCompRateByLineGrp(GetCompRateByLineGrpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTran")]
        GetSettleTranRp GetSettleTran(GetSettleTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCommissionSummary")]
        GetCommissionSummaryRp GetCommissionSummary(GetCommissionSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranDtlSum")]
        GetSettleTranDtlSumRp GetSettleTranDtlSum(GetSettleTranDtlSumRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleLocationPeriod")]
        GetSettleLocationPeriodRp GetSettleLocationPeriod(GetSettleLocationPeriodRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCommissionCard")]
        GetCommissionCardRp GetCommissionCard(GetCommissionCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_IOUStatus")]
        GetAgentSummary_IOUStatusRp GetAgentSummary_IOUStatus(GetAgentSummary_IOUStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateMSYSValueByRowID")]
        string UpdateMSYSValueByRowID(UpdateMSYSValueByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateCustomerForSettleTranInstant")]
        RollsMary.Wcf.ResponseModels.SetBaseRp UpdateCustomerForSettleTranInstant(SetSettleInstantInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSettleTran")]
        string SetProcessSettleTran(SetSettleTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleTran")]
        string SetSettleTran(SetSettleTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndPeriod")]
        int? GetMthEndPeriod(GetMthEndPeriodRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/WriteUserEnquiryLog")]
        string WriteUserEnquiryLog(RollsMary.Data.RequestModels.WriteUserEnquiryLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettlementCurrList")]
        GetSettlementCurrListRp GetSettlementCurrList(GetSettlementCurrListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettlementCurrList")]
        GetSettlementCurrLstRp GetSettlementCurrLst(GetSettlementCurrLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckSettleItemFinish")]
        bool CheckSettleItemFinish(CheckSettleItemFinishRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndServiceLog")]
        GetMthEndServiceLogRp GetMthEndServiceLog(GetMthEndServiceLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndInfo")]
        GetMthEndInfoRp GetMthEndInfo(GetMthEndInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndRecCount")]
        string[] GetMthEndRecCount(GetMthEndRecCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/spzDelMthEndInfo")]
        string spzDelMthEndInfo(spzDelMthEndInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantInfo")]
        GetSettleInstantInfoRp GetSettleInstantInfo(GetSettleInstantInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerForST")]
        GetCustomerForSTRp GetCustomerForST(GetCustomerForSTRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranInstantBySettleTranNo")]
        GetSettleTranInstantBySettleTranNoRp GetSettleTranInstantBySettleTranNo(GetSettleTranInstantBySettleTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranInstant")]
        GetSettleTranInstantRp GetSettleTranInstant(GetSettleTranInstantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUpdateCustomerForSettleTranInstant")]
        SetUpdateCustomerForSettleTranInstantRp SetUpdateCustomerForSettleTranInstant(SetUpdateCustomerForSettleTranInstantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUpdateInstantConfirmPrintOut")]
        SetUpdateInstantConfirmPrintOutRp SetUpdateInstantConfirmPrintOut(SetUpdateInstantConfirmPrintOutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGroupMarkerSettle")]
        string SetGroupMarkerSettle(SetGroupMarkerSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGenGroupMarkerSettleRt")]
        string SetGenGroupMarkerSettle(SetGenGroupMarkerSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantPrintOut")]
        GetSettleInstantPrintOutRp GetSettleInstantPrintOut(GetSettleInstantPrintOutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantRolling")]
        GetSettleInstantRollingRp GetSettleInstantRolling(GetSettleInstantRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantRollingV2")]
        GetSettleInstantRollingV2Rp GetSettleInstantRollingV2(GetSettleInstantRollingV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGroupMarkerSettle")]
        GetGroupMarkerSettleRp GetGroupMarkerSettle(GetGroupMarkerSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGroupMarkerSettleDtl")]
        GetGroupMarkerSettleDtlRp GetGroupMarkerSettleDtl(GetGroupMarkerSettleRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantRollingDtl")]
        GetSettleInstantRollingDtlRp GetSettleInstantRollingDtl(GetSettleInstantRollingDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstant")]
        SetSettleInstantRp SetSettleInstant(SetSettleInstantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantV2")]
        SetSettleInstantV2Rp SetSettleInstantV2(SetSettleInstantV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftAuthHasRight")]
        GetShiftAuthHasRightRp GetShiftAuthHasRight(GetShiftAuthHasRighRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCommByDrinkGrp")]
        GetAgentCommByDrinkGrpRp GetAgentCommByDrinkGrp(GetAgentCommByDrinkGrpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerByAgentCodeIn")]
        GetCustomerByAgentCodeInRp GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSSentSuccessful")]
        GetSMSSentSuccessfulRp GetSMSSentSuccessful(GetSMSSentSuccessfulRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantSetManila")]
        GetSettleInstantSetManilaRp GetSettleInstantSetManila(GetSettleInstantSetManilaRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettlePeriodList")]
        GetSettlePeriodListRp GetSettlePeriodList(GetSettlePeriodListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCalcChipTranInterest")]
        GetCalcChipTranInterestRp GetCalcChipTranInterest(GetCalcChipTranInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipIntTmpBatchNo")]
        GetChipIntTmpBatchNoRp GetChipIntTmpBatchNo(GetChipIntTmpBatchNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipIntTmpCount")]
        RollsMary.Wcf.ResponseModels.CountRp GetChipIntTmpCount(GetChipIntTmpCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranForInterestCount")]
        RollsMary.Wcf.ResponseModels.CountRp GetChipTranForInterestCount(GetChipTranForInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranForChkDuplicateRunInterestCount")]
        RollsMary.Wcf.ResponseModels.CountRp GetChipTranForChkDuplicateRunInterestCount(GetChipTranForChkDuplicateRunInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranForInterest")]
        GetChipTranForInterestRp GetChipTranForInterest(GetChipTranForInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetInterestRate")]
        GetInterestRateRp GetInterestRate(GetInterestRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranInterest")]
        GetChipTranInterestRp GetChipTranInterest(GetChipTranInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/spqGetSettleInstantInfo")]
        spqGetSettleInstantInfoRp spqGetSettleInstantInfo(spqGetSettleInstantInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCodeIn")]
        GetAgentByCodeInRp GetAgentByCodeIn(GetAgentByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBonusPoints")]
        GetBonusPointsRp GetBonusPoints(GetBonusPointsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBonusPoints_ByRowID")]
        GetBonusPoints_ByRowIDRp GetBonusPoints_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBonusPoints")]
        ResponseModels.SetBaseRp SetBonusPoints(SetBonusPointsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBonusPointsLog")]
        GetBonusPointsLogRp GetBonusPointsLog(GetBonusPointsLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBonusPointsLog")]
        ResponseModels.SetBaseRp SetBonusPointsLog(SetBonusPointsLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenBonusPoints")]
        ResponseModels.OnlyMsgRp GenBonusPoints(GenBonusPointsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplexCommSummary")]
        GetComplexCommSummaryRp GetComplexCommSummary(GetComplexCommSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GeteSettleTranAdditionalFee")]
        GeteSettleTranAdditionalFeeRp GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcesseSettleTranAdditionalFee")]
        SetProcesseSettleTranAdditionalFeeRp SetProcesseSettleTranAdditionalFee(SetProcesseSettleTranAdditionalFeeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranComplexLst")]
        GetSettleTranComplexRp GetSettleTranComplexLst(GetSettleTranComplexRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranMgmDtl")]
        GetSettleTranMgmDtlRp GetSettleTranMgmDtl(GetSettleTranMgmDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDefaultInstantCardByAgentCodeIn")]
        GetInstantCardRp GetDefaultInstantCardByAgentCodeIn(GetInstantCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleTranPaid")]
        SetSettleTranComplexRp SetSettleTranPaid(SetSettleTranPaidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranByGuid")]
        GetSettleTranByGuidRp GetSettleTranByGuid(GetSettleTranByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPenaltyCentre")]
        SetPenaltyCentreRp SetPenaltyCentre(SetPenaltyCentreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndFxRate")]
        GetMthEndFxRateRp GetMthEndFxRate(GetMthEndFxRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPenaltyCentre")]
        SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleTranAdminMode")]
        SetSettleTranAdminModeRp SetSettleTranAdminMode(SetSettleTranAdminModeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOutstandingBFPointListByAgent_Settlement")]
        GetOutstandingBFPointListByAgent_SettlementRp GetOutstandingBFPointListByAgent_Settlement(GetOutstandingBFPointListByAgent_SettlementRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Remain")]
        GetIOUTran_RemainRp GetIOUTran_Remain(GetIOUTran_RemainRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranLst")]
        GetBFTranLstRp GetBFTranLst(GetBFTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranTransfer_ByRowID")]
        GetBFTranTransfer_ByRowIDRp GetBFTranTransfer_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranTransferLst")]
        GetBFTranTransferLstRp GetBFTranTransferLst(GetBFTranTransferLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessBFTranTransfer")]
        ResponseModels.OnlyMsgRp SetProcessBFTranTransfer(SetProcessBFTranTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTran_ByGuid")]
        GetBFTran_ByGuidRp GetBFTran_ByGuid(GetBFTran_ByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranExpense")]
        GetSettleTranExpenseRp GetSettleTranExpense(GetSettleTranExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGroupMarkerTrade")]
        SetGroupMarkerTradeRp SetGroupMarkerTrade(SetGroupMarkerTradeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChip_ByLocation")]
        GetChip_ByLocationRp GetChip_ByLocation(GetChip_ByLocationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleItemSet_Special")]
        ResponseModels.OnlyMsgRp SetSettleItemSet_Special(SetSettleItemSet_SpecialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEasyBetMthEndInfo")]
        GetEasyBetMthEndInfoRp GetEasyBetMthEndInfo(GetEasyBetMthEndInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceLog")]
        GetServiceLogRp GetServiceLog(GetServiceLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetEasyBetMthEndSettle")]
        string SetEasyBetMthEndSettle(SetEasyBetMthEndSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantCommSetLst")]
        GetSettleInstantCommSetLstRp GetSettleInstantCommSetLst(GetSettleInstantCommSetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantCommSet")]
        ResponseModels.OnlyMsgRp SetSettleInstantCommSet(SetSettleInstantCommSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantCommSetProcess")]
        ResponseModels.OnlyMsgRp SetSettleInstantCommSetProcess(SetSettleInstantCommSetProcessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantCardSetLst")]
        GetSettleInstantCardSetLstRp GetSettleInstantCardSetLst(GetSettleInstantCardSetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantCardSet")]
        ResponseModels.OnlyMsgRp SetSettleInstantCardSet(SetSettleInstantCardSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantCardSetProcess")]
        ResponseModels.OnlyMsgRp SetSettleInstantCardSetProcess(SetSettleInstantCardSetProcessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantCardSetLst_ByAgent")]
        GetSettleInstantCardSetLst_ByAgentRp GetSettleInstantCardSetLst_ByAgent(GetSettleInstantCardSetLst_ByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantRollingV3")]
        GetSettleInstantRollingV3Rp GetSettleInstantRollingV3(GetSettleInstantRollingV3Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstantRollingV3_ByTranNo")]
        GetSettleInstantRollingV3_ByTranNoRp GetSettleInstantRollingV3_ByTranNo(GetSettleInstantRollingV3_ByTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantV3")]
        SetSettleInstantV3Rp SetSettleInstantV3(SetSettleInstantV3Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSettleInstantV3_ByTranNo")]
        SetSettleInstantV3_ByTranNoRp SetSettleInstantV3_ByTranNo(SetSettleInstantV3_ByTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChip_ByCompNo")]
        GetChip_ByCompNoRp GetChip_ByCompNo(GetChip_ByCompNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOutLineSettleItemSet")]
        GetOutLineSettleItemSetRp GetOutLineSettleItemSet(GetOutLineSettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranMthForOpenTranRequest")]
        GetSettleTranMthForOpenTranRequestRp GetSettleTranMthForOpenTranRequest(GetSettleTranMthForOpenTranRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranComplexLst_HKD")]
        GetSettleTranComplex_HKDRp GetSettleTranComplexLst_HKD(GetSettleTranComplexRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleInstant_ChipTranGuid")]
        GetSettleInstant_ChipTranGuidRp GetSettleInstant_ChipTranGuid(GetSettleInstant_ChipTranGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentWynnPointSpecialSetLst")]
        GetAgentWynnPointSpecialSetLstRp GetAgentWynnPointSpecialSetLst(GetAgentWynnPointSpecialSetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentWynnPointSpecialSetByRowID")]
        GetAgentWynnPointSpecialSetByRowIDRp GetAgentWynnPointSpecialSetByRowID(GetAgentWynnPointSpecialSetByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessAgentWynnPointSpecialSet")]
        SetProcessAgentWynnPointSpecialSetRp SetProcessAgentWynnPointSpecialSet(SetProcessAgentWynnPointSpecialSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWynnPointByAgent")]
        GetWynnPointByAgentRp GetWynnPointByAgent(GetWynnPointByAgentRt pRt);
    }
}