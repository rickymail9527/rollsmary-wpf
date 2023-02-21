using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Rolling;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IRollingService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreSourceStatus")]
        string SetRollingCentreSourceStatus(SetRollingCentreSourceStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCenterPitLst")]
        GetRollingCenterPitLstRp GetRollingCenterPitLst(GetRollingCenterPitLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranForUpdateByCage")]
        GetRollTranForUpdateByCageRp GetRollTranForUpdateByCage(GetRollTranForUpdateByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlForUpdate")]
        GetRollTranDtlForUpdateRp GetRollTranDtlForUpdate(GetRollTranDtlForUpdateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlRatio")]
        GetRollTranDtlRatioRp GetRollTranDtlRatio(GetRollTranDtlRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTranForRollingRef")]
        GetIOUTranForRollingRefRp GetIOUTranForRollingRef(GetIOUTranForRollingRefRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTranForRollingUpdate")]
        GetIOUTranForRollingUpdateRp GetIOUTranForRollingUpdate(GetIOUTranForRollingUpdateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentInfoForRolling")]
        GetAgentInfoForRollingRp GetAgentInfoForRolling(GetAgentInfoForRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterRollingRollTran")]
        GetCounterRollingRollTranRp GetCounterRollingRollTran(GetCounterRollingRollTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtl_RollingRt")]
        GetForeignTranDtl_RollingRp GetForeignTranDtl_Rolling(GetForeignTranDtl_RollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingTranDtl")]
        string SetRollingTranDtl(SetRollingTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingTranDtlUpd")]
        string SetRollingTranDtlUpd(SetRollingTranDtlUpdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperationCounterBalAudit")]
        GetOperationCounterBalAuditRp GetOperationCounterBalAudit(GetOperationCounterBalAuditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTranForCounter")]
        GetIOUTranForCounterRp GetIOUTranForCounter(GetIOUTranForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTranForCounter")]
        GetSpecialIOUTranForCounterRp GetSpecialIOUTranForCounter(GetSpecialIOUTranForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranForCounter")]
        GetCapitalTranForCounterRp GetCapitalTranForCounter(GetCapitalTranForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlForCounter")]
        GetRollTranDtlForCounterRp GetRollTranDtlForCounter(GetRollTranDtlForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateRollingForCounter")]
        GetOperateRollingForCounterRp GetOperateRollingForCounter(GetOperateRollingForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranForCounter")]
        GetChipTranForCounterRp GetChipTranForCounter(GetChipTranForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterBal")]
        GetCounterBalRp GetCounterBal(GetCounterBalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterChipTranLst")]
        GetCounterChipTranLstRp GetCounterChipTranLst(GetCounterChipTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterBalAudit")]
        GetCounterBalAuditRp GetCounterBalAudit(GetCounterBalAuditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterChipTran")]
        GetCounterChipTranRp GetCounterChipTran(GetCounterChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterRollInfo")]
        GetCounterRollInfoRp GetCounterRollInfo(GetCounterRollInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterBalDtl")]
        GetCounterBalDtlRp GetCounterBalDtl(GetCounterBalDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperationCounterBal")]
        string SetOperationCounterBal(SetOperationCounterBalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterBalDetails")]
        GetCounterBalDetailsRp GetCounterBalDetails(GetCounterBalDetailsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterBalDtl")]
        SetCountbalDtlRp SetCounterBalDtl(SetCounterBalDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingTran")]
        GetRollingTranRp GetRollingTran(GetRollingTranRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlByTranNo")]
        GetRollingTranDtlByTranNoRp GetRollTranDtlByTranNo(GetRollingTranDtlByTranNoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlByTranNo")]
        GetRollTranDtlByTranNo_PrintRp GetRollTranDtlByTranNo_Print(GetRollingTranDtlByTranNoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterRollingPrincipalDtl")]
        GetCounterRollingPrincipalDtlRp GetCounterRollingPrincipalDtl(GetCounterRollingPrincipalDtlRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateRollTranDtlOperate")]
        string UpdateRollTranDtlOperate(UpdateRollTranDtlOperateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ERollTranRecordInsertXML")]
        ERollTranRecordInsertXMLRp ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CounterRollOutSide")]
        string CounterRollOutSide(CounterRollOutSideRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActiveRpt")]
        ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompSummary")]
        GetCompSummaryRp GetCompSummary(GetCompSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompSummaryTotal")]
        GetCompSummaryTotalRp GetCompSummaryTotal(GetCompSummaryTotalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterBal")]
        string SetCounterBal(SetCounterBalRt pRt);

        #region "CounterBalV2"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterBalV3")]
        SetCounterBalV3Rp SetCounterBalV3(SetCounterBalV3Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterRollInfoV2")]
        GetCounterRollInfoV2Rp GetCounterRollInfoV2(GetCounterRollInfoV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterBalAuditV2")]
        GetCounterBalAuditV2Rp GetCounterBalAuditV2(GetCounterBalAuditV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterChipTranV2")]
        GetCounterChipTranV2Rp GetCounterChipTranV2(GetCounterChipTranV2Rt pRt);

        //GetCounterCustChipTran
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterCustChipTran")]
        GetCounterCustChipTranRp GetCounterCustChipTran(GetCounterCustChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterBalAuditV2")]
        ResponseModels.SetBaseRp SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompSummaryTotal_AppsPay")]
        GetCompSummaryTotal_AppsPayRp GetCompSummaryTotal_AppsPay(GetCompSummaryTotal_AppsPayRt pRt);

        #endregion "CounterBalV2"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemoteOperation")]
        GetRemoteOperationRp GetRemoteOperation(GetRemoteRollingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetActionRemoteOperation")]
        SetActionRemoteOperationRp SetActionRemoteOperation(SetActionRemoteOperationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetActionRemoteRollingRt")]
        GetActionRemoteRollingRp GetActionRemoteRolling(GetActionRemoteRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranForCounter")]
        GetCustomerChipTranForCounterRp GetCustomerChipTranForCounter(GetCustomerChipTranForCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateTelbStatus")]
        UpdateTelbStatusRp UpdateTelbStatus(UpdateTelbStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/PropsChipFundIn")]
        PropsChipFundInRp PropsChipFundIn(PropsChipFundInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentBPlayRollInfo")]
        GetAgentBPlayRollInfoRp GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCash")]
        GetRollingCashRp GetRollingCash(GetRollingCashRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMCustomerTelbLogBySessionID")]
        GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelebetLog_Rolling")]
        GetCustomerTelebetLog_RollingRp GetCustomerTelebetLog_Rolling(GetCustomerTelebetLog_RollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessCustExternalRoll")]
        SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterRollingCheckOut")]
        SetCounterRollingCheckOutRp SetCounterRollingCheckOut(SetCounterRollingCheckOutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreChipI")]
        SetRollingCentreChipIRp SetRollingCentreChipI(SetRollingCentreChipIRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreChipI_Withdraw")]
        SetRollingCentreChipI_WithdrawRp SetRollingCentreChipI_Withdraw(SetRollingCentreChipI_WithdrawRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreExchange")]
        SetRollingCentreExchangeRp SetRollingCentreExchange(SetRollingCentreExchangeRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreExchangeV2")]
        SetRollingCentreExchangeV2Rp SetRollingCentreExchangeV2(SetRollingCentreExchangeV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingV2")]
        SetRollingBatchRp SetRollingV2(SetRollingBatchRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterRolling")]
        SetCounterRollingRp SetCounterRolling(SetCounterRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetRollingRequest")]
        SetTelebetRollingRequestRp SetTelebetRollingRequest(SetTelebetRollingRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetRollingRequest")]
        GetTelebetRollingRequestRp GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTbRolling")]
        GetRollTranTBListRp GetTbRolling(GetRollTranTBListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentFollowForMDClient")]
        SetAgentFollowForMDClientRp SetAgentFollowForMDClient(SetAgentFollowForMDClientRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQuickTranRequestWithLoginUsr")]
        SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentExtByAgentCodeIn")]
        GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSIntroduceFollowStaffTemplateType")]
        GetSMSIntroduceFollowStaffTemplateTypeRp GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl")]
        GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterBalV3_RollingAmt")]
        GetCounterBalV3_RollingAmtRp GetCounterBalV3_RollingAmt(GetCounterBalV3_RollingAmtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIsCreateQualified")]
        GetAgentIsCreateQualifiedRp GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCenterLst")]
        GetRollingCenterLstRp GetRollingCenterLst(GetRollingCenterLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCenterDetailsLst")]
        GetRollingCenterDetailsLstRp GetRollingCenterDetailsLst(GetRollingCenterDetailsLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCenterSourceHistory")]
        GetRollingCenterSourceHistoryRp GetRollingCenterSourceHistory(GetRollingCenterSourceHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCenterSourceHistory_RollingCard")]
        GetRollingCenterSourceHistory_RollingCardRp GetRollingCenterSourceHistory_RollingCard(GetRollingCenterSourceHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreAgentIOU")]
        GetRollingCentreAgentIOURp GetRollingCentreAgentIOU(GetRollingCentreAgentIOURt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreInfo")]
        GetRollingCentreInfoRp GetRollingCentreInfo(GetRollingCentreInfoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingBatchGuidByTranNo")]
        GetRollingBatchGuidByTranNoRp GetRollingBatchGuidByTranNo(GetRollingBatchGuidByTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCenterSourceHistoryICR_RollingCard")]
        GetRollingCenterSourceHistoryICR_RollingCardRp GetRollingCenterSourceHistoryICR_RollingCard(GetRollingCenterSourceHistoryICR_RollingCardRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUOutstandingByAgent")]
        GetIOUOutstandingByAgentRp GetIOUOutstandingByAgent(GetIOUOutstandingByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCardCodeV2")]
        GetCardCodeV2Rp GetCardCodeV2(GetCardCodeV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterRollingPrincipalDtlForRollingCentre")]
        GetCounterRollingPrincipalDtlForRollingCentreRp GetCounterRollingPrincipalDtlForRollingCentre(GetCounterRollingPrincipalDtlForRollingCentreRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitRequestList")]
        GetPitRequestListRp GetPitRequestList(GetPitRequestListRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitRequestListCount")]
        GetPitRequestListCountRp GetPitRequestListCount(GetPitRequestListCountRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitRequestTransferAllTran")]
        GetPitRequestTransferAllTranRp GetPitRequestTransferAllTran(GetPitRequestTransferAllTranRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPitRequestCageAction")]
        string SetPitRequestCageAction(SetPitRequestCageActionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPitRequestCageIVR")]
        string SetPitRequestCageIVR(SetPitRequestCageIVRRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreRtnLastMthRolling")]
        SetRollingCentreRtnLastMthRollingRp SetRollingCentreRtnLastMthRolling(SetRollingCentreRtnLastMthRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreExchangeLog")]
        GetRollingCentreExchangeLogRp GetRollingCentreExchangeLog(GetRollingCentreExchangeLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreExchangeCurr")]
        GetRollingCentreExchangeCurrRp GetRollingCentreExchangeCurr(GetRollingCentreInfoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreRtnCurr")]
        SetRollingCentreRtnCurrRp SetRollingCentreRtnCurr(SetRollingCentreRtnCurrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitRequestDtl")]
        GetPitRequestDtlRp GetPitRequestDtl(GetPitRequestDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreSpecialRatioCheck")]
        GetRollingCentreSpecialRatioCheckRp GetRollingCentreSpecialRatioCheck(GetRollingCentreSpecialRatioCheckRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreRatio")]
        GetRollingCentreRatioRp GetRollingCentreRatio(GetRollingCentreInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreInOut")]
        GetRollingCentreInOutRp GetRollingCentreInOut(GetRollingCentreInOutRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreInOut")]
        SetRollingCentreInOutRp SetRollingCentreInOut(SetRollingCentreInOutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtl_ByGuid")]
        GetRollTranDtl_ByGuidRp GetRollTranDtl_ByGuid(GetRollTranDtl_ByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentrePreCheckOut")]
        GetRollingCentrePreCheckOutRp GetRollingCentrePreCheckOut(GetRollingCentrePreCheckOutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingSummaryByTranNo")]
        GetRollingSummaryByTranNoRp GetRollingSummaryByTranNo(GetRollingSummaryByTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreResume")]
        SetRollingCentreResumeRp SetRollingCentreResume(SetRollingCentreResumeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlByTranNo_CheckOut")]
        GetRollTranDtlByTranNo_CheckOutRp GetRollTranDtlByTranNo_CheckOut(GetRollingTranDtlByTranNoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentrePoker")]
        SetRollingCentrePokerRp SetRollingCentrePoker(SetRollingCentrePokerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListInfoByMatchKeyV2")]
        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollingCentreAgentRelateLog")]
        SetRollingCentreAgentRelateLogRp SetRollingCentreAgentRelateLog(SetRollingCentreAgentRelateLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreAgentRelateLog")]
        GetRollingCentreAgentRelateLogRp GetRollingCentreAgentRelateLog(GetRollingCentreAgentRelateLogRt pRt);

        #region SUNERP

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentOverdueMarkerSummaryByAgentCodeIn")]
        GetAgentOverdueMarkerSummaryByAgentCodeInRp GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentProfileConditionSetByAgentCodeIn")]
        GetAgentProfileConditionSetByAgentCodeInRp GetAgentProfileConditionSetByAgentCodeIn(GetAgentProfileConditionSetByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetPropsChipTranByRowId")]
        SetTelebetPropsChipTranByRowIdRp SetTelebetPropsChipTranByRowId(SetTelebetPropsChipTranByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollInfo")]
        GetPokerAgentRollInfoRp GetPokerAgentRollInfo(GetPokerAgentRollInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProgramCentreAgent")]
        GetProgramCentreAgentRp GetProgramCentreAgent(GetProgramCentreAgentRt pRt);
        #endregion
    }
}
