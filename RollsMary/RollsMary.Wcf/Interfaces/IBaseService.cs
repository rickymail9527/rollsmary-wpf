
using System.ServiceModel;
using System.ServiceModel.Web;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.RequestModels.CRMBar;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Base;
using RollsMary.Wcf.ResponseModels.CRMBar;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IService1" in both code and config file together.
    [ServiceContract]
    public interface IBaseService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckActionAuthority")]
        GetCheckActionAuthorityRp GetCheckActionAuthority(GetCheckActionAuthorityRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpTranCard_ByRowId")]
        GetExpTranCard_ByRowIDRp GetExpTranCard_ByRowId(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GeteSettleTranAdditionalFee")]
        GeteSettleTranAdditionalFeeRp GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettlePeriodList")]
        GetSettlePeriodListRp GetSettlePeriodList(GetSettlePeriodListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByAgentCodeUC")]
        GetAgentByAgentCodeUCRp GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFurtherInfoByAgentCodeUC")]
        GetAgentFurtherInfoByAgentCodeUCRp GetAgentFurtherInfoByAgentCodeUC(GetAgentFurtherInfoByAgentCodeUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentReferrerUC")]
        GetAgentReferrerUCRp GetAgentReferrerUC(GetAgentReferrerUCRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransferCentre")]
        SetTransferCentreRp SetTransferCentre(SetTransferCentreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerUCRt")]
        GetCustomerUCRp GetCustomerUC(GetCustomerUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRowID")]
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument")]
        SetDocumentRp SetDocument(SetDocumentRt pRt); //ReverseProxy

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocumentWithAgentContract")]
        SetDocumentWithAgentContractRp SetDocumentWithAgentContract(SetDocumentWithAgentContractRt pRt); //ReverseProxy

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByCategoryType")]
        GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentInfoForRolling")]
        GetAgentInfoForRollingUCRp GetAgentInfoForRolling(GetAgentInfoForRollingUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByAgentCode")]
        GetAgentByAgentCodeRp GetAgentByAgentCode(GetAgentByAgentCodeUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentLock")]
        SetAgentLockRp SetAgentLock(SetAgentLockRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLock_ByRowID")]
        GetAgentLock_ByRowIDRp GetAgentLock_ByRowID(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRAuthPerson")]
        GetIVRAuthPersonRp GetIVRAuthPerson(GetIVRAuthPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByKey")]
        GetAgent_ByKeyRp_Base GetAgent_ByKey(GetByAgentCodeIn_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgent")]
        SetAgentRp_Base SetAgent(SetAgentRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPrintoutAlignLst")]
        GetPrintoutAlignLstRp GetPrintoutAlignLst(GetPrintoutAlignLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTree")]
        GetAgentTreeRp GetAgentTree(GetAgentTreeRt_Base pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMS")]
        //string SetProcessSMS(RollsMary.Data.RequestModels.SMS.SetProcessSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPrintoutAlignLst")]
        SetPrintoutAlignRp SetPrintoutAlign(SetPrintoutAlignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr")]
        GetUserRp GetUser(GetUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUser")]
        SetUserRp SetUser(SetUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetInvokeUpdateMUsr")]
        OnlyMsgRp_Base SetUsr(SetUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenStaffCardActCode")]
        GenStaffCardActCodeRp GenStaffCardActCode(GenStaffCardActCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUserByUsrId")]
        GetMUserByUsrIdRp GetMUserByUsrId(GetMUserByUsrIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerByTelbCustIdOrRId")]
        GetCustomerByTelbCustIdOrRIdRp GetCustomerByTelbCustIdOrRId(GetCustomerByTelbCustIdOrRIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunctionFilter")]
        GetFunctionFilterRp GetFunctionFilter(GetFunctionFilterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFunctionFilter")]
        SetFunctionFilterRp SetFunctionFilter(SetFunctionFilterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUserEnquiryLog")]
        SetUserEnquiryLogRp SetUserEnquiryLog(SetUserEnquiryLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRelation")]
        GetAgentRelationRp GetAgentRelation(GetAgentRelationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRelation_Display")]
        GetAgentRelation_DisplayRp GetAgentRelation_Display(GetAgentRelationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentRelation")]
        SetAgentRelationRp SetAgentRelation(SetAgentRelationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLabel")]
        GetAgentLabelRp GetAgentLabel(GetAgentLabelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemarkHistoryList")]
        GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFlowSet")]
        GetFlowSetRp GetFlowSet(GetFlowSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFlowData")]
        GetDataTableRp_Base GetFlowData(GetFlowDataRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCardCode")]
        GetCardCodeRp GetCardCode(GetCardCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Base_ByRowID")]
        ResponseModels.GetByRowIdRp<GetIOUTran_Base_ByRowIDResult> GetIOUTran_Base_ByRowID(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran_Base_ByRowID")]
        ResponseModels.GetByRowIdRp<GetChipTran_Base_ByRowIDResult> GetChipTran_Base_ByRowID(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran_Base_ByGuid")]
        GetChipTran_Base_ByGuidRp GetChipTran_Base_ByGuid(GetChipTran_Base_ByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_Base_ByRowID")]
        ResponseModels.GetByRowIdRp<GetCapitalTran_Base_ByRowIDResult> GetCapitalTran_Base_ByRowID(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTran_Base_ByRowID")]
        ResponseModels.GetByRowIdRp<GetSpecialIOUTran_Base_ByRowIDResult> GetSpecialIOUTran_Base_ByRowID(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Base_RptAust")]
        ResponseModels.GetByRowIdRp<GetIOUTran_Base_RptAustResult> GetIOUTran_Base_RptAust(GetIOUTran_Base_RptAustRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Base_PrintData")]
        ResponseModels.GetByRowIdRp<GetIOUTran_Base_PrintDataResult> GetIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTran_Base_PrintData")]
        ResponseModels.GetByRowIdRp<GetSpecialIOUTran_Base_PrintDataResult> GetSpecialIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFoodDrinkBalSummary")]
        GetFoodDrinkBalSummaryRp GetFoodDrinkBalSummary(GetFoodDrinkBalSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFoodDrinkBalSummary_V2")]
        GetFoodDrinkBalSummary_V2Rp GetFoodDrinkBalSummary_V2(GetFoodDrinkBalSummary_V2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_BASE")]
        GetUsrSMSTel_BASERp GetUsrSMSTel_BASE(GetUsrSMSTel_BASERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTransferAllTran")]
        GetTransferAllTranRp GetTransferAllTran(GetByGUIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranCommSummary")]
        GetSettleTranCommSummaryRp GetSettleTranCommSummary(GetSettleTranCommSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPointAndCommByYearMth")]
        GetAgentPointAndCommByYearMthRp GetAgentPointAndCommByYearMth(GetAgentPointAndCommByYearMthRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransferCentreRollBack")]
        SetTransferCentreRollBackRp SetTransferCentreRollBack(SetTransferCentreRollBackRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingSummaryValues")]
        GetAccountingSummaryValuesRp GetAccountingSummaryValues(GetAccountingSummaryValuesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBaseExcelExport")]
        GetBaseExcelExportRp GetBaseExcelExport(GetBaseExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenBaseAccessToken")]
        GenBaseAccessTokenRp GenBaseAccessToken(GenBaseAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeIn")]
        GetAgentAuthList_ByAgentCodeInRp GetAgentAuthList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSubLevelList_ByAgentCodeIn")]
        GetAgentSubLevelList_ByAgentCodeInRp GetAgentSubLevelList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCustomerList_ByAgentCodeIn")]
        GetAgentCustomerList_ByAgentCodeInRp GetAgentCustomerList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentRollRank")]
        //GetAgentRollRankRp GetAgentRollRank(GetAgentRollRankRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentIOU")]
        //GetAgentIOURp GetAgentIOU(GetAgentIOURt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit")]
        //GetAgentCreditRp GetAgentCredit(GetAgentCreditRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentRollingFlow")]
        //GetAgentRollingFlowRp GetAgentRollingFlow(GetAgentRollingFlowRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeCRMDash")]
        //GetAgentTypeCRMDashRp GetAgentTypeCRMDash(GetAgentTypeCRMDashRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentCustWLSettleInstant")]
        //GetAgentCustWLSettleInstantRp GetAgentCustWLSettleInstant(GetAgentCustWLSettleInstantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_V2")]
        GetAgentSummaryCredit_UpLvl_V2Rp GetAgentSummaryCredit_UpLvl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_Dtl_V2")]
        GetAgentSummaryCredit_UpLvl_Dtl_V2Rp GetAgentSummaryCredit_UpLvl_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_Dtl_V2")]
        GetAgentSummaryCredit_Dtl_V2Rp GetAgentSummaryCredit_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_FreezeDtl")]
        GetAgentSummaryCredit_FreezeDtlRp GetAgentSummaryCredit_FreezeDtl(GetAgentSummaryCredit_FreezeDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndFxRate")]
        GetMthEndFxRateRp GetMthEndFxRate(GetMthEndFxRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetMthEndFxRate")]
        SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCentroidPersonCheckHTML")]
        GetCentroidPersonCheckHTMLRp GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHtml")]
        GetHtmlRp GetHtml(GetHtmlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Base_GroupIOU")]
        GetIOUTran_Base_GroupIOURp GetIOUTran_Base_GroupIOU(GetIOUTran_Base_GroupIOURt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCreditLabel")]
        GetAgentCreditLabelRp GetAgentCreditLabel(GetAgentCreditLabelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranDtlSumDeduct_Base")]
        GetSettleTranDtlSumDeduct_BaseRp GetSettleTranDtlSumDeduct_Base(GetSettleTranDtlSumDeduct_BaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleTranDtlSumPointExpDtl_Base")]
        GetSettleTranDtlSumPointExpDtl_BaseRp GetSettleTranDtlSumPointExpDtl_Base(GetSettleTranDtlSumPointExpDtl_BaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_OverdueCnt")]
        GetAgentSummaryCredit_OverdueCntRp GetAgentSummaryCredit_OverdueCnt(GetAgentSummaryCredit_OverdueCntRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_RollingMonthLst")]
        GetAgentSummary_RollingMonthLstRp GetAgentSummary_RollingMonthLst(GetAgentSummary_RollingMonthLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLock_ByAgentAction")]
        GetAgentLock_ByAgentActionRp GetAgentLock_ByAgentAction(GetAgentLock_ByAgentActionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptCommunicationList")]
        GetDeptCommunicationListRp GetDeptCommunicationList(GetDeptCommunicationListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptCommunication")]
        SetDeptCommunicationRp SetDeptCommunication(SetDeptCommunicationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_IOUPenalty_V2")]
        GetAgentSummaryCredit_IOUPenalty_V2Rp GetAgentSummaryCredit_IOUPenalty_V2(GetAgentSummaryCredit_IOUPenalty_V2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuth_UserControl")]
        GetAgentAuth_UserControlRp GetAgentAuth_UserControl(GetByAgentCodeIn_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUser_UserControl")]
        GetUser_UserControlRp GetUser_UserControl();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_Base")]
        GetTeamMemberList_BaseRp GetTeamMemberList_Base(GetTeamMemberList_BaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamList_Base")]
        GetTeamList_BaseRp GetTeamList_Base(GetTeamList_BaseRt pRt);

        #region Agent Auth list
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_AgentCode")]
        GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_AgentCode")]
        GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFPointSummary_ByAgentCodeIn")]
        GetBFPointSummary_ByAgentCodeInRp GetBFPointSummary_ByAgentCodeIn(GetBFPointSummary_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMthEndCurrList")]
        GetMthEndCurrListRp GetMthEndCurrList(GetMthEndCurrListRt pRt);


        #region CRMBar
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentProfile")]
        GetAgentProfileRp GetAgentProfile(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollow")]
        GetAgentFollowRp GetAgentFollow(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollow_Leader")]
        GetAgentFollow_LeaderRp GetAgentFollow_Leader(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentType_tags")]
        GetAgentType_tagsRp GetAgentType_tags(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPerformance")]
        GetAgentPerformanceRp GetAgentPerformance(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPerformance_Rolling")]
        GetAgentPerformance_RollingRp GetAgentPerformance_Rolling(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit_SUNCRM")]
        GetAgentCredit_SUNCRMRp GetAgentCredit_SUNCRM(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit_tags")]
        GetAgentCredit_tagsRp GetAgentCredit_tags(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCheckIn")]
        GetAgentCheckInRp GetAgentCheckIn(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCheckIn_tags")]
        GetAgentCheckIn_tagsRp GetAgentCheckIn_tags(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentGamingProducts")]
        GetAgentGamingProductsRp GetAgentGamingProducts(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentWinLossDtl")]
        GetAgentWinLossDtlRp GetAgentWinLossDtl(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentExpenses")]
        GetAgentExpensesRp GetAgentExpenses(GetAgentCRMBarByKeyRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLastActivity")]
        GetAgentLastActivityRp GetAgentLastActivity(GetAgentCRMBarByKeyRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCheckinActivities")]
        GetAgentCheckinActivitiesRp GetAgentCheckinActivities(GetAgentCRMBarByKeyRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCheckinActivitiesDtl")]
        GetAgentCheckinActivitiesDtlRp GetAgentCheckinActivitiesDtl(GetAgentCRMBarByKeyRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFavoriteVIPHotel")]
        GetAgentFavoriteVIPHotelRp GetAgentFavoriteVIPHotel(GetAgentCRMBarByKeyRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTreeView")]
        GetAgentTreeViewRp GetAgentTreeView(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSchedule")]
        GetAgentScheduleRp GetAgentSchedule(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentComment")]
        GetAgentCommentRp GetAgentComment(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMeetUp")]
        GetAgentMeetUpRp GetAgentMeetUp(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMeetUpDtl")]
        GetAgentMeetUpDtlRp GetAgentMeetUpDtl(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMeetUpV2")]
        GetAgentMeetUpV2Rp GetAgentMeetUpV2(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPreferenceAndInterest")]
        GetAgentPreferenceAndInterestRp GetAgentPreferenceAndInterest(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentShoppingRecord")]
        GetAgentShoppingRecordRp GetAgentShoppingRecord(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentBenefitToList")]
        BenefitToListRp GetAgentBenefitToList(GetAgentCRMBarByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentScheduleByDate")]
        SUNCRM_GetAgentScheduleByDateRp SUNCRM_GetAgentScheduleByDate(SUNCRM_GetAgentScheduleByDateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentActivityDate")]
        SUNCRM_GetAgentActivityDateRp SUNCRM_GetAgentActivityDate(SUNCRM_GetAgentActivityDateRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPreferenceAndInterestV2_Master")]
        GetAgentPreferenceAndInterestV2_MasterRp GetAgentPreferenceAndInterestV2_Master();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPreferenceAndInterestV2_Details")]
        GetAgentPreferenceAndInterestV2_DetailsRp GetAgentPreferenceAndInterestV2_Details(GetAgentCRMBarByKeyRt pRt);

        #endregion CRMBar

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/PostIpad3BO")]
        OnlyMsgRp_Base PostIpad3BO(PostIpad3BORt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLabel_MD")]
        GetAgentLabelMDRp GetAgentLabel_MD(GetAgentLabelMDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetNameCard")]
        GetNameCardRp GetNameCard(GetNameCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetNameCardLst")]
        GetNameCardLstRp GetNameCardLst(GetNameCardLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetNameCard")]
        SetNameCardRp SetNameCard(SetNameCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRSuccess")]
        GetIVRSuccessRp GetIVRSuccess(GetIVRSuccessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIVRSuccess")]
        SetIVRSuccessRp SetIVRSuccess(SetIVRSuccessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerRemark")]
        GetCustomerRemarkRp GetCustomerRemark(GetCustomerRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIdentityLst")]
        GetAgentIdentityLstRp GetAgentIdentityLst(GetAgentIdentityLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCalendarInfoByDate")]
        GetCalendarInfoByDateRp GetCalendarInfoByDate(GetCalendarInfoByDateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCalendarInfoList")]
        GetCalendarInfoListRp GetCalendarInfoList(GetCalendarInfoListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCalendarInfo")]
        GetCalendarInfoRp GetCalendarInfo(GetCalendarInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCalendarInfo")]
        OnlyMsgRp_Base SetCalendarInfo(SetCalendarInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryPhoto")]
        GetAgentSummaryPhotoRp GetAgentSummaryPhoto(GetAgentSummaryPhotoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunctionSearchPanel")]
        GetFunctionSearchPanelRp GetFunctionSearchPanel(GetFunctionSearchPanelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_Base")]
        GetMD_AgentDataAnalysis_BaseRp GetMD_AgentDataAnalysis_Base(GetMD_AgentDataAnalysis_BaseRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMobileStatus")]
        string GetAgentMobileStatus(string endPoint, string pAgentCodeIn);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentList_MDD")]
        GetMDAgentList_MDDRp GetMDAgentList_MDD(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentNewAssignList_MDD")]
        GetMDAgentNewAssignList_MDDRp GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentTransferList_MDD")]
        GetMDAgentTransferList_MDDRp GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTripListByRollInTime")]
        GetAgentTripListByRollInTimeRp GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentTripList_MonthSchedule_MDD")]
        GetMDAgentTripList_MonthSchedule_MDDRp GetMDAgentTripList_MonthSchedule_MDD(GetMDAgentTripList_MonthSchedule_MDDRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentTripList_Month_MDD")]
        GetMDAgentTripList_Month_MDDRp GetMDAgentTripList_Month_MDD(GetMDAgentTripList_Month_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_MDD")]
        GetTeamMemberList_MDDRp GetTeamMemberList_MDD(GetTeamMemberList_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamAnalysis")]
        GetMDTeamAnalysisRp GetMDTeamAnalysis(GetMDTeamAnalysisRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSHistoryBySMSType")]
        GetSMSHistoryBySMSTypeRp GetSMSHistoryBySMSType(GetSMSHistoryBySMSTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentTripDtlList_Month_MDD")]
        GetMDAgentTripDtlList_Month_MDDRp GetMDAgentTripDtlList_Month_MDD(GetMDAgentTripDtlList_Month_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentLstByRefRID")]
        GetDocumentLstByRefRIDRp GetDocumentLstByRefRID(GetDocumentLstByRefRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamContact")]
        GetMDTeamContactRp GetMDTeamContact(GetMDTeamContactRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDBossPhoto_ByAgentCodeIn")]
        GetMDBossPhoto_ByAgentCodeInRp GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckIVR")]
        GetCheckIVRRp GetCheckIVR(GetCheckIVRRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByGuid")]
        GetDocumentByGuidRp GetDocumentByGuid(GetDocumentByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByGuidSUNERP")]
        GetDocumentByGuidRp GetDocumentByGuidSUNERP(GetDocumentByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentList_MDD_V2")]
        GetMDAgentList_MDD_V2Rp GetMDAgentList_MDD_V2(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowTeamMember_ByAgentCodeIn")]
        GetFollowTeamMember_ByAgentCodeInRp GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_V3")]
        GetAgentSummaryCredit_UpLvl_V3Rp GetAgentSummaryCredit_UpLvl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_Dtl_V3")]
        GetAgentSummaryCredit_UpLvl_Dtl_V3Rp GetAgentSummaryCredit_UpLvl_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm")]
        GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_Dtl_V3")]
        GetAgentSummaryCredit_Dtl_V3Rp GetAgentSummaryCredit_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUDial")]
        GetIOUDialRp GetIOUDial(GetByRowIdRt_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUDialDtl")]
        GetIOUDialDtlRp GetIOUDialDtl(GetByRowIdRt_Base pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSTemplateByTemplatePrefix")]
        GetSMSTemplateByTemplatePrefixRp GetSMSTemplateByTemplatePrefix(GetSMSTemplateByTemplatePrefixRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIOUDial")]
        SetIOUDialRp SetIOUDial(SetIOUDialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSLang_ByAgentCodeIn")]
        GetSMSLang_ByAgentCodeInRp GetSMSLang_ByAgentCodeIn(GetSMSLang_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Meeting")]
        GetMD_AgentDataAnalysis_V2_Manage_MeetingRp GetMD_AgentDataAnalysis_V2_Manage_Meeting(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRecentAgentBenefitsListV2")]

        GetRecentAgentBenefitsListV2Rp GetRecentAgentBenefitsListV2(GetRecentAgentBenefitsListV2Rt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Dinner")]
        GetMD_AgentDataAnalysis_V2_Manage_DinnerRp GetMD_AgentDataAnalysis_V2_Manage_Dinner(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPointExp_V2")]
        GetAgentPointExp_V2Rp GetAgentPointExp_V2(GetAgentPointExp_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollCombo")]
        GetRollComboRp GetRollCombo(GetRollComboRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByAgentCodeIn")]
        GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetApiGoogleTranslate")]
        SetApiGoogleTranslateRp SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPreviewPrintOutInfo")]
        GetPreviewPrintOutInfoRp GetPreviewPrintOutInfo(GetPreviewPrintOutInfoRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthTelByAgentCodeIn")]

        GetAgentAuthTelByAgentCodeInRp GetAgentAuthTelByAgentCodeIn(GetAgentAuthTelByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTransferAllTran_Print")]
        GetTransferAllTran_PrintRp GetTransferAllTran_Print(GetByGUIDRt pRt);




        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCard")]
        GetAgentCardRp GetAgentCard(GetAgentCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSuggestCompAmount")]
        GetAgentSuggestCompAmountRp GetSuggestCompAmount(GetSuggestCompAmountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallModifyBenefits")]
        CallModifyBenefitsRp CallModifyBenefits(CallModifyBenefitsRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_FreezeSource")]
        GetCapitalTran_FreezeSourceRp GetCapitalTran_FreezeSource(GetCapitalTran_FreezeSourceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl_Base")]
        GetBPlayTranDtl_BaseRp GetBPlayTranDtl_Base(GetBPlayTranDtl_BaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_CountTel")]
        GetUsrSMSTel_CountTelRp GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt);

        #region "SUNERP"
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByCategoryDocType")]
        GetDocumentByCategoryDocTypeRp GetDocumentByCategoryDocType(GetDocumentByCategoryDocTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByCategoryTypeSUNERP")]
        GetDocumentByCategoryTypeRp GetDocumentByCategoryTypeSUNERP(GetDocumentByCategoryTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocumentSUNERP")]
        SetDocumentRp SetDocumentSUNERP(SetDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUpItemListByTypes")]
        GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentCalendar")]
        SUNCRM_GetAgentCalendarRp SUNCRM_GetAgentCalendar(SUNCRM_GetAgentCalendarRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentActivityList")]
        SUNCRM_GetAgentActivityListRp SUNCRM_GetAgentActivityList(SUNCRM_GetAgentActivityListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentActivityCount")]
        SUNCRM_GetAgentActivityCountRp SUNCRM_GetAgentActivityCount(SUNCRM_GetAgentActivityCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentBenefitsLst")]
        GetAgentBenefitsLstRp GetAgentBenefitsLst(GetAgentBenefitsLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListInfoByMatchKeyV2")]
        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRelatedOutstanding")]
        GetAgentRelatedOutstandingRp GetAgentRelatedOutstanding(GetAgentRelatedOutstandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSAgentOutstanding")]
        GetSMSAgentOutstandingRp GetSMSAgentOutstanding(GetSMSAgentOutstandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRecentPitTranData")]
        GetRecentPitTranDataRp GetRecentPitTranData(GetRecentPitTranDataRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSAgentCreditLabel")]
        GetSMSAgentCreditLabelRp GetSMSAgentCreditLabel(GetByAgentCodeIn_Base pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIsSkipAgentRelatedOutstandingAuthRight")]
        string GetIsSkipAgentRelatedOutstandingAuthRight(long pUserRid, string pViewModelCode);
        #endregion
    }
}
