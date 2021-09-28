using RollsMary.Rolling.RollingService;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Rolling.Service {
    public interface IRollingRepository {
        Task<GetRollTranForUpdateByCageRp> GetRollTranForUpdateByCage(GetRollTranForUpdateByCageRt pRt);
        Task<string> SetRollingCentreSourceStatus(SetRollingCentreSourceStatusRt pRt);

        Task<GetRollTranDtlForUpdateRp> GetRollTranDtlForUpdate(long pRollTranTranNo);
        Task<GetRollingCenterPitLstRp> GetRollingCenterPitLstAsync(GetRollingCenterPitLstRt pRt);
        Task<GetRollTranDtlRatioRp> GetRollTranDtlRatio(long pReferRID);

        Task<GetIOUTranForRollingRefRp> GetIOUTranForRollingRef(GetIOUTranForRollingRefRt pRt);

        GetIOUTranForRollingUpdateRp GetIOUTranForRollingUpdate(GetIOUTranForRollingUpdateRt pRt);

        Task<GetAgentInfoForRollingRp> GetAgentInfoForRolling(GetAgentInfoForRollingRt pRt);

        Task<GetCounterRollingRollTranRp> GetCounterRollingRollTran(GetCounterRollingRollTranRt pRt);

        Task<GetForeignTranDtl_RollingRp> GetForeignTranDtl_Rolling(GetForeignTranDtl_RollingRt pRt);

        Task<string> SetRollingTranDtl(List<GetRollTranDtl_ByRowIDResult> pData, char pActionType);

        Task<string> SetRollingTranDtlUpd(List<GetRollTranDtlForUpdateResult> pData);

        Task<SetTelebetRollingRequestRp> SetTelebetRollingRequest(GetTelebetRollingRequestResult pData, char pActionType);

        Task<GetCounterBalRp> GetCounterBal(GetCounterBalRt pRt);

        Task<GetCounterChipTranLstRp> GetCounterChipTranLst(GetCounterChipTranLstRt pRt);

        Task<GetCounterBalAuditRp> GetCounterBalAudit(GetCounterBalAuditRt pRt);

        Task<GetOperationCounterBalAuditRp> GetOperationCounterBalAudit(GetOperationCounterBalAuditRt pRt);

        Task<GetIOUTranForCounterRp> GetIOUTranForCounter(GetIOUTranForCounterRt pRt);

        Task<GetTelebetRollingRequestRp> GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt);

        Task<GetSpecialIOUTranForCounterRp> GetSpecialIOUTranForCounter(GetSpecialIOUTranForCounterRt pRt);

        Task<GetCapitalTranForCounterRp> GetCapitalTranForCounter(GetCapitalTranForCounterRt pRt);

        Task<GetOperateRollingForCounterRp> GetOperateRollingForCounter(GetOperateRollingForCounterRt pRt);

        Task<GetRollTranDtlForCounterRp> GetRollTranDtlForCounter(GetRollTranDtlForCounterRt pRt);

        Task<GetChipTranForCounterRp> GetChipTranForCounter(GetChipTranForCounterRt pRt);

        Task<GetCounterChipTranRp> GetCounterChipTran(GetCounterChipTranRt pRt);

        Task<GetCounterRollInfoRp> GetCounterRollInfo(GetCounterRollInfoRt pRt);

        Task<GetCounterBalDtlRp> GetCounterBalDtl(GetCounterBalDtlRt pRt);

        Task<string> SetOperationCounterBal(SetOperationCounterBalRt pRt);

        Task<GetCounterBalDetailsRp> GetCounterBalDetails(GetCounterBalDetailsRt pRt);

        Task<SetCountbalDtlRp> SetCounterBalDtl(SetCounterBalDtlRt pRt);

        Task<GetRollingTranRp> GetRollingTran(GetRollingTranRt pRt);

        Task<GetRollingTranDtlByTranNoRp> GetRollingTranDtlByTranNo(GetRollingTranDtlByTranNoRt pRt);
        GetRollTranDtlByTranNo_PrintRp GetRollTranDtlByTranNo_Print(GetRollingTranDtlByTranNoRt pRt);

        Task<GetRollTranDtlByTranNo_CheckOutRp> GetRollTranDtlByTranNo_CheckOut(GetRollingTranDtlByTranNoRt pRt);

        Task<GetCounterRollingPrincipalDtlRp> GetCounterRollingPrincipalDtl(GetCounterRollingPrincipalDtlRt pRt);

        Task<String> UpdateRollTranDtlOperate(UpdateRollTranDtlOperateRt pRt);

        Task<ERollTranRecordInsertXMLRp> ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt);

        GetAgentBPlayRollInfoRp GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt);

        Task<UpdateTelbStatusRp> UpdateTelbStatus(UpdateTelbStatusRt pRt);

        Task<PropsChipFundInRp> PropsChipFundIn(PropsChipFundInRt pRt);

        Task<String> CounterRollOutSide(CounterRollOutSideRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetActiveRptRp> GetActiveReport(string pRt);

        Task<GetCompSummaryRp> GetCompSummary(GetCompSummaryRt pRt);

        Task<GetCompSummaryTotalRp> GetCompSummaryTotal(GetCompSummaryTotalRt pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);

        Task<String> SetCounterBal(SetCounterBalRt pRt);

        GetRollingCashRp GetRollingCash(GetRollingCashRt pRt);

        #region "CounterBalV2 櫃數表V2"
        Task<SetCounterBalV3Rp> SetCounterBalV3Async(SetCounterBalV3Rt pRt);
        Task<GetCounterRollInfoV2Rp> GetCounterRollInfoV2(GetCounterRollInfoV2Rt pRt);
        Task<GetCounterBalAuditV2Rp> GetCounterBalAuditV2(GetCounterBalAuditV2Rt pRt);
        Task<GetCounterChipTranV2Rp> GetCounterChipTranV2(GetCounterChipTranV2Rt pRt);
        Task<GetCounterCustChipTranRp> GetCounterCustChipTran(GetCounterCustChipTranRt pRt);
        Task<SetBaseRp> SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt);
        Task<GetCompSummaryTotal_AppsPayRp> GetCompSummaryTotal_AppsPay(GetCompSummaryTotal_AppsPayRt pRt);

        #endregion "CounterBalV2 櫃數表V2"

        Task<GetRemoteOperationRp> GetRemoteOperationLst(GetRemoteRollingLstRt pRt);

        Task<SetActionRemoteOperationRp> SetActionRemoteOperation(SetActionRemoteOperationRt pRt);

        Task<GetActionRemoteRollingRp> GetActionRemoteRolling(GetActionRemoteRollingRt pRt);

        Task<GetCustomerChipTranForCounterRp> GetCustomerChipTranForCounter(GetCustomerChipTranForCounterRt pRt);
        GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt);
        GetCustomerTelebetLog_RollingRp GetCustomerTelebetLog_Rolling(GetCustomerTelebetLog_RollingRt pRt);

        Task<SetProcessCustExternalRollRp> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt);

        Task<SetCounterRollingCheckOutRp> SetCounterRollingCheckOutAsync(SetCounterRollingCheckOutRt pRt);

        Task<SetCounterRollingRp> SetCounterRollingAsync(SetCounterRollingRt pRt);

        Task<GetRollTranTBListRp> GetTbRollingAsync(GetRollTranTBListRt pRt);

        Task<SetAgentFollowForMDClientRp> SetAgentFollowForMDClientAsync(SetAgentFollowForMDClientRt pRt);
        Task<SetQuickTranRequestWithLoginUsrRp> SetQuickTranRequestWithLoginUsrAsync(SetQuickTranRequestWithLoginUsrRt pRt);

        GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt);
        Task<GetAgentExtByAgentCodeInRp> GetAgentExtByAgentCodeInAsync(GetAgentExtByAgentCodeInRt pRt);

        Task<GetSMSIntroduceFollowStaffTemplateTypeRp> GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt);

        Task<GetBPlayTranDtlRp> GetBPlayTranDtlAsync(GetBPlayTranDtlRt pRt);

        GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt);

        Task<GetAgentIsCreateQualifiedRp> GetAgentIsCreateQualifiedAsync(GetAgentIsCreateQualifiedRt pRt);

        GetAgentIsCreateQualifiedRp GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt);

        Task<GetRollingCenterLstRp> GetRollingCenterLstAsync(GetRollingCenterLstRt pRt);

        Task<GetRollingCenterDetailsLstRp> GetRollingCenterDetailsLstAsync(GetRollingCenterDetailsLstRt pRt);

        Task<GetRollingCenterSourceHistoryRp> GetRollingCenterSourceHistoryAsync(GetRollingCenterSourceHistoryRt pRt);

        Task<GetRollingCenterSourceHistory_RollingCardRp> GetRollingCenterSourceHistory_RollingCardAsync(GetRollingCenterSourceHistoryRt pRt);

        Task<GetRollingCentreAgentIOURp> GetRollingCentreAgentIOUAsync(GetRollingCentreAgentIOURt pRt);

        GetRollingCentreInfoRp GetRollingCentreInfo(GetRollingCentreInfoRt pRt);

        Task<SetRollingBatchRp> SetRollingV2(SetRollingBatchRt pRt);

        Task<GetRollingBatchGuidByTranNoRp> GetRollingBatchGuidByTranNoAsync(GetRollingBatchGuidByTranNoRt pRt);

        Task<SetRollingCentreChipIRp> SetRollingCentreChipIAsync(SetRollingCentreChipIRt pRt);

        Task<GetRollingCenterSourceHistoryICR_RollingCardRp> GetRollingCenterSourceHistoryICR_RollingCardAsync(GetRollingCenterSourceHistoryICR_RollingCardRt pRt);

        GetRollingCenterSourceHistoryICR_RollingCardRp GetRollingCenterSourceHistoryICR_RollingCard(GetRollingCenterSourceHistoryICR_RollingCardRt pRt);

        Task<SetRollingCentreChipI_WithdrawRp> SetRollingCentreChipI_WithdrawAsync(SetRollingCentreChipI_WithdrawRt pRt);

        SetRollingCentreExchangeRp SetRollingCentreExchange(SetRollingCentreExchangeRt pRt);

        SetRollingCentreExchangeV2Rp SetRollingCentreExchangeV2(SetRollingCentreExchangeV2Rt pRt);

        Task<GetIOUOutstandingByAgentRp> GetIOUOutstandingByAgentAsync(GetIOUOutstandingByAgentRt pRt);

        Task<GetCardCodeV2Rp> GetCardCodeV2Async(GetCardCodeV2Rt pRt);

        GetCardCodeV2Rp GetCardCodeV2(GetCardCodeV2Rt pRt);

        Task<GetCounterRollingPrincipalDtlForRollingCentreRp> GetCounterRollingPrincipalDtlForRollingCentre(GetCounterRollingPrincipalDtlForRollingCentreRt pRt);

        Task<GetPitRequestListRp> GetPitRequestList(GetPitRequestListRt pRt);

        Task<GetPitRequestTransferAllTranRp> GetPitRequestTransferAllTran(GetPitRequestTransferAllTranRt pRt);

        GetPitRequestListCountRp GetPitRequestListCount(GetPitRequestListCountRt pRt);

        Task<string> SetPitRequestCageAction(SetPitRequestCageActionRt pRt);
        Task<string> SetPitRequestCageIVR(SetPitRequestCageIVRRt pRt);
        Task<SetRollingCentreRtnLastMthRollingRp> SetRollingCentreRtnLastMthRollingAsync(SetRollingCentreRtnLastMthRollingRt pRt);

        GetRollingCentreExchangeLogRp GetRollingCentreExchangeLog(GetRollingCentreExchangeLogRt pRt);

        Task<GetRollingCentreExchangeCurrRp> GetRollingCentreExchangeCurrAsync(GetRollingCentreInfoRt pRt);

        SetRollingCentreRtnCurrRp SetRollingCentreRtnCurr(SetRollingCentreRtnCurrRt pRt);

        Task<GetPitRequestDtlRp> GetPitRequestDtl(GetPitRequestDtlRt pRt);

        Task<GetAgentOverdueMarkerSummaryByAgentCodeInRp> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt);
        Task<GetRollingCentreSpecialRatioCheckRp> GetRollingCentreSpecialRatioCheckAsync(GetRollingCentreSpecialRatioCheckRt pRt);

        Task<GetRollingCentreRatioRp> GetRollingCentreRatioAsync(GetRollingCentreInfoRt pRt);

        Task<GetRollingCentreInOutRp> GetRollingCentreInOutAsync(GetRollingCentreInOutRt pRt);

        SetRollingCentreInOutRp SetRollingCentreInOut(SetRollingCentreInOutRt pRt);

        Task<GetRollingCentrePreCheckOutRp> GetRollingCentrePreCheckOutAsync(GetRollingCentrePreCheckOutRt pRt);

        Task<GetRollTranDtl_ByGuidRp> GetRollTranDtl_ByGuidAsync(GetRollTranDtl_ByGuidRt pRt);

        GetRollTranDtl_ByGuidRp GetRollTranDtl_ByGuid(GetRollTranDtl_ByGuidRt pRt);

        GetRollingSummaryByTranNoRp GetRollingSummaryByTranNo(GetRollingSummaryByTranNoRt pRt);

        SetRollingCentreResumeRp SetRollingCentreResume(SetRollingCentreResumeRt pRt);

        Task<SetRollingCentrePokerRp> SetRollingCentrePokerAsync(SetRollingCentrePokerRt pRt);

        Task<GetAgentProfileConditionSetByAgentCodeInRp> GetAgentProfileConditionSetByAgentCodeIn(GetAgentProfileConditionSetByAgentCodeInRt pRt);

        Task<GetPokerAgentRollInfoRp> GetPokerAgentRollInfo(GetPokerAgentRollInfoRt pRt);
        Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);
        Task<SetRollingCentreAgentRelateLogRp> SetRollingCentreAgentRelateLogAsync(SetRollingCentreAgentRelateLogRt pRt);
        Task<GetRollingCentreAgentRelateLogRp> GetRollingCentreAgentRelateLogAsync(GetRollingCentreAgentRelateLogRt pRt);
    }
}
