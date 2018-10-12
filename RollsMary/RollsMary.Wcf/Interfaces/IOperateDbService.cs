using RollsMary.Data.RequestModels.OperateDb;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.OperateDb;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IOperateDbService" in both code and config file together.
    [ServiceContract]
    public interface IOperateDbService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEnquiryTranLog")]
        GetEnquiryTranLogRp GetEnquiryTranLog(GetEnquiryTranLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompLst")]
        GetOperateCompLstRp GetOperateCompLst(GetOperateCompLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompDtl")]
        GetOperateCompDtlRp GetOperateCompDtl(GetOperateCompDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompDtlByAgentCodeIn")]
        GetOperateCompDtlRp GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompCredit")]
        GetOperateCompCreditRp GetOperateCompCredit(GetOperateCompCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateCompCredit")]
        ResponseModels.OnlyMsgRp SetOperateCompCredit(SetOperateCompCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateComp")]
        SetOperateCompRp SetOperateComp(SetOperateCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateCompDtl")]
        ResponseModels.OnlyMsgRp SetOperateCompDtl(SetOperateCompDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranCompLst")]
        GetOperateTranCompLstRp GetOperateTranCompLst(GetOperateTranCompLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl")]
        GetOperateTranDtlRp GetOperateTranDtl(GetOperateTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranLst")]
        GetOperateTranLstRp GetOperateTranLst(GetOperateTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranCount")]
        GetOperateTranCountRp GetOperateTranCount(GetOperateTranCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranIOULst")]
        GetOperateTranIOULstRp GetOperateTranIOULst(GetOperateTranIOULstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtlPhotoLst")]
        GetOperateTranDtlPhotoLstRp GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranCustHisLst")]
        GetOperateTranCustHisLstRp GetOperateTranCustHisLst(GetOperateTranCustHisLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranSettleDtlByOperateTranRID")]
        GetOperateTranSettleDtlByOperateTranRIDRp GetOperateTranSettleDtlByOperateTranRID(GetOperateTranSettleDtlByOperateTranRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUpByTypeLst")]
        GetLookUpByTypeLstRp GetLookUpByTypeLst(GetLookUpByTypeLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckOperateStatusBeforeSettle")]
        CheckOperateStatusBeforeSettleRp CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/EOperateSettleProcess")]
        EOperateSettleProcessRp EOperateSettleProcess(EOperateSettleProcessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranByRefNo")]
        GetOperateTranByRefNoRp GetOperateTranByRefNo(GetOperateTranByRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSOperateCustStatus")]
        GetSMSOperateCustStatusRp GetSMSOperateCustStatus(GetSMSOperateCustStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSOperateShareTelLst")]
        GetSMSOperateShareTelRp GetSMSOperateShareTelLst(GetSMSOperateShareTelLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionOperate")]
        ActionOperateRp ActionOperate(ActionOperateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRouteList")]
        GetRouteListRp GetRouteList(GetRouteListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSDtl")]
        GetSMSDtlRp GetSMSDtl(GetSMSDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMS")]
        GetSMSRp GetSMS(GetSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSMessageLang")]
        GetSMSMessageLangRp GetSMSMessageLang(GetSMSMessageLangRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSMSDtl")]
        GetSMSDtlByIdRp SetSMSDtl(SetSMSDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/WriteUserEnquiryLog")]
        string WriteUserEnquiryLog(RollsMary.Data.RequestModels.WriteUserEnquiryLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_GetValue_GetRollTranDtlByOperateTranDtlRID")]
        GetRollTranDtlByOperateTranDtlRIDRp OP_GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_GetOperateGameSiteLst")]
        GetOperateGameSiteLstRp OP_GetOperateGameSiteLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_GetOperateAvailableGameSiteLst")]
        GetOperateGameSiteLstRp OP_GetOperateAvailableGameSiteLst(GetOperateAvailableGameSiteLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckOperateSettleCutOff")]
        CheckOperateSettleCutOffRp CheckOperateSettleCutOff(CheckOperateSettleCutOffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranDtlPhoto")]
        SetOperateTranDtlPhotoRp SetOperateTranDtlPhoto(SetOperateTranDtlPhotoRt pRt);
        #region "營運每日資訊表"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateSMS")]
        GetOperateSMSRp GetOperateSMS(GetOperateSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranSMS")]
        ResponseModels.OnlyMsgRp SetOperateTranSMS(SetOperateTranSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenOperateDailySMS")]
        ResponseModels.OnlyMsgRp GenOperateDailySMS(GenOperateDailySMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenOperateDailySMS")]
        ResponseModels.OnlyMsgRp SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_SetChangeAppsPassword")]
        ResponseModels.OnlyMsgRp OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl_PLACE")]
        GetOperateTranDtl_PLACERp GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessOperatingApproval")]
        SetProcessOperatingApprovalRp SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranStaff")]
        GetOperateTranStaffRp GetOperateTranStaff(GetOperateTranStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranStaff")]
        SetOperateTranStaffRp SetOperateTranStaff(SetOperateTranStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_GetAllShiftUser")]
        OP_GetAllShiftUserRp OP_GetAllShiftUser(Data.WS_OP.OP_GetAllShiftUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_GetShiftUser_OperateFollow")]
        OP_GetShiftUser_OperateFollowRp OP_GetShiftUser_OperateFollow(Data.WS_OP.OP_GetShiftUser_OperateFollowRt pRt);
        #endregion
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranSeqSectionSite")]
        GetOperateTranSeqSectionSiteRp GetOperateTranSeqSectionSite(GetOperateTranSeqSectionSiteRt pRt);

        #region "FaceProcess"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDetectFace")]
        GetDetectFaceRp GetDetectFace(GetDetectFaceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIdentifyFace")]
        GetIdentifyFaceRp GetIdentifyFace(GetIdentifyFaceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranFace")]
        ResponseModels.OnlyMsgRp SetOperateTranFace(SetOperateTranFaceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/DeleteFacePhoto")]
        ResponseModels.OnlyMsgRp DeleteFacePhoto(DeleteFacePhotoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl_ByCustomerRID")]
        GetOperateTranDtl_ByCustomerRIDRp GetOperateTranDtl_ByCustomerRID(GetOperateTranDtl_ByCustomerRIDRt pRt);
        #endregion "FaceProcess"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranSection")]
        SetOperateTranSectionRp SetOperateTranSection(SetOperateTranSectionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranCustInfo")]
        GetIdentifyFaceRp GetOperateTranCustInfo(GetDetectFaceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl_ByCustomerList")]
        GetOperateTranDtl_ByCustomerListRp GetOperateTranDtl_ByCustomerList(GetOperateTranDtl_ByCustomerListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateLoacationGrpDtl")]
        GetOperateLoacationGrpDtlRp GetOperateLoacationGrpDtl(GetOperateLocationMappingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_GetValue_GetOperateLoacationGrpLst")]
        GetOperateLoacationGrpLstRp OP_GetValue_GetOperateLoacationGrpLst(Data.WS_OP.OP_GetValue_GetOperateLocationGrpLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OP_SetOperateLocationGrp")]
        ResponseModels.OnlyMsgRp OP_SetOperateLocationGrp(Data.WS_OP.OP_SetOperateLocationGrpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateGameSite")]
        ResponseModels.OnlyMsgRp SetOperateGameSite(Data.WS_OP.OP_SetOperateLocationGrpRt pRt, SetOperateLocationMappingRt pMappingRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateLocationMapping")]
        ResponseModels.OnlyMsgRp SetOperateLocationMapping(SetOperateLocationMappingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckOperateGameSite")]
        CheckOperateGameSiteRp CheckOperateGameSite(CheckOperateGameSiteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftUser_SameOperate")]
        GetShiftUser_SameOperateRp GetShiftUser_SameOperate(GetShiftUser_SameOperateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranSectionTemp")]
        GetOperateTranSectionTempRp GetOperateTranSectionTemp(GetOperateTranSectionTempRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranSectionTempForCheck")]
        GetOperateTranSectionTempForCheckRp GetOperateTranSectionTempForCheck(GetOperateTranSectionTempForCheckRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "GetDocumentByRowID")]
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "GetDocumentByRowID")]
        GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "SetDocument")]
        SetDocumentRp SetDocument(SetDocumentRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomer")]
        GetCustomerRp GetCustomer(GetCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerFilter")]
        GetCustomerFilterRp GetCustomerFilter(GetCustomerFilterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomer")]
        SetCustomerRp SetCustomer(SetCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtlCapital")]
        GetOperateTranDtlCapitalRp GetOperateTranDtlCapital(GetOperateTranDtlCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranComp_Resend")]
        GetOperateTranComp_ResendRp GetOperateTranComp_Resend(GetOperateTranComp_ResendRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCustPhotoByDocument")]
        GetOperateCustPhotoByDocumentRp GetOperateCustPhotoByDocument(GetOperateCustPhotoByDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranCustFace")]
        ResponseModels.OnlyMsgRp SetOperateTranCustFace(SetOperateTranCustFaceRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerMappingByCustRID")]
        GetCustomerMappingByCustRIDRp GetCustomerMappingByCustRID(GetCustomerMappingByCustRIDRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomerMapping")]
        ResponseModels.OnlyMsgRp SetCustomerMapping(SetCustomerMappingRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerMappingLst")]
        GetCustomerMappingLstRp GetCustomerMappingLst(GetCustomerMappingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTableHisList")]
        GetOperateTableHisListRp GetOperateTableHisList(GetOperateTableHisListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTableHis_ByRowID")]
        GetOperateTableHis_ByRowIDRp GetOperateTableHis_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTableHis")]
        ResponseModels.OnlyMsgRp SetOperateTableHis(SetOperateTableHisRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowStaffLst")]
        GetFollowStaffLstRp GetFollowStaffLst(GetFollowStaffLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranFollowLst")]
        GetOperateTranFollowLstRp GetOperateTranFollowLst(GetOperateTranFollowLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateLocationMapping")]
        GetOperateLocationMappingRp GetOperateLocationMapping(GetOperateLocationMappingRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessOperateTranFollow")]
        ResponseModels.OnlyMsgRp SetProcessOperateTranFollow(SetProcessOperateTranFollowRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOpFollowShift")]
        SetOpFollowShiftRp SetOpFollowShift(SetOpFollowShiftRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOpFollowShiftLst")]
        GetOpFollowShiftLstRp GetOpFollowShiftLst(GetOpFollowShiftLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOpFollowShift_ByRowID")]
        GetOpFollowShift_ByRowIDRp GetOpFollowShift_ByRowID(GetOpFollowShift_ByRowIDRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllLookUpByTypeLst")]
        GetAllLookUpByTypeLstRp GetAllLookUpByTypeLst(GetAllLookUpByTypeLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOpFollowStaffLstForChoose")]
        GetOpFollowStaffLstForChooseRp GetOpFollowStaffLstForChoose(GetOpFollowStaffLstForChooseRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOpStaffLocationMovement")]
        ResponseModels.OnlyMsgRp SetOpStaffLocationMovement(SetOpStaffLocationMovementRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrListForOperate")]
        GetUsrListForOperateRp GetUsrListForOperate(GetUsrListForOperateRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessOpFollowStaff")]
        ResponseModels.OnlyMsgRp SetProcessOpFollowStaff(SetProcessOpFollowStaffRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranFollowAllMovementsByRefNo")]
        GetOperateTranFollowAllMovementsByRefNoRp GetOperateTranFollowAllMovementsByRefNo(GetOperateTranFollowAllMovementsByRefNoRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTableHisListByRefNo")]
        GetOperateTableHisListByRefNoRp GetOperateTableHisListByRefNo(GetOperateTableHisListByRefNoRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranFollowByRefNo")]
        GetOperateTranFollowByRefNoRp GetOperateTranFollowByRefNo(GetOperateTranFollowByRefNoRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessOperateTranFollowMovement")]
        ResponseModels.OnlyMsgRp SetProcessOperateTranFollowMovement(SetProcessOperateTranFollowMovementRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMOpFollowShiftLst")]
        GetMOpFollowShiftLstRp GetMOpFollowShiftLst(GetMOpFollowShiftLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMOpFollowShift_ByRowID")]
        GetMOpFollowShift_ByRowIDRp GetMOpFollowShift_ByRowID(GetMOpFollowShift_ByRowIDRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMOpFollowShift")]
        ResponseModels.OnlyMsgRp SetProcessMOpFollowShift(SetProcessMOpFollowShiftRt pRt);
    }
}