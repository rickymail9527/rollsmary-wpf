using RollsMary.Operate.OperateDbService;
using System.Threading.Tasks;

namespace RollsMary.Operate.Service {
    public interface IOperateDbRepository {
        Task<GetEnquiryTranLogRp> GetEnquiryTranLog(GetEnquiryTranLogRt pRt);

        Task<GetOperateCompLstRp> GetOperateCompLst(GetOperateCompLstRt pRt);

        Task<GetOperateCompDtlRp> GetOperateCompDtl(GetOperateCompDtlRt pRt);

        Task<GetOperateCompDtlRp> GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt);

        Task<GetOperateCompCreditRp> GetOperateCompCredit(GetOperateCompCreditRt pRt);

        Task<OnlyMsgRp> SetOperateCompCredit(SetOperateCompCreditRt pRt);

        Task<SetOperateCompRp> SetOperateComp(SetOperateCompRt pRt);

        Task<OnlyMsgRp> SetOperateCompDtl(SetOperateCompDtlRt pRt);

        Task<GetOperateTranCompLstRp> GetOperateTranCompLst(GetOperateTranCompLstRt pRt);

        Task<GetOperateTranDtlRp> GetOperateTranDtl(GetOperateTranDtlRt pRt);

        Task<GetOperateTranLstRp> GetOperateTranLst(GetOperateTranLstRt pRt);

        Task<GetOperateTranCountRp> GetOperateTranCount(GetOperateTranCountRt pRt);

        Task<GetOperateTranIOULstRp> GetOperateTranIOULst(GetOperateTranIOULstRt pRt);

        Task<GetOperateTranDtlPhotoLstRp> GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoLstRt pRt);

        Task<GetOperateTranCustHisLstRp> GetOperateTranCustHisLst(GetOperateTranCustHisLstRt pRt);

        Task<GetOperateTranSettleDtlByOperateTranRIDRp> GetOperateTranSettleDtlByOperateTranRID(GetOperateTranSettleDtlByOperateTranRIDRt pRt);

        GetLookUpByTypeLstRp GetLookUpByTypeLst(GetLookUpByTypeLstRt pRt);

        Task<CheckOperateStatusBeforeSettleRp> CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt);

        Task<EOperateSettleProcessRp> EOperateSettleProcess(EOperateSettleProcessRt pRt);

        Task<GetOperateTranByRefNoRp> GetOperateTranByRefNo(GetOperateTranByRefNoRt pRt);

        Task<GetSMSOperateCustStatusRp> GetSMSOperateCustStatus(GetSMSOperateCustStatusRt pRt);

        Task<GetSMSOperateShareTelRp> GetSMSOperateShareTelLst(GetSMSOperateShareTelLstRt pRt);

        Task<GetOperateSMSRp> GetOperateSMS(GetOperateSMSRt pRt);

        Task<ActionOperateRp> ActionOperate(ActionOperateRt pRt);
        Task<GetSMSRp> GetSMS(GetSMSRt pRt);

        Task<GetSMSDtlRp> GetSMSDtl(GetSMSDtlRt pRt);
        Task<GetSMSMessageLangRp> GetSMSMessageLang(GetSMSMessageLangRt pRt);
        Task<GetSMSDtlByIdRp> SetSMSDtl(SetSMSDtlRt pRt);
        Task<string> WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt);
        Task<OnlyMsgRp> GenOperateDailySMS(GenOperateDailySMSRt pRt);
        Task<OnlyMsgRp> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        Task<GetRollTranDtlByOperateTranDtlRIDRp> OP_GetRollTranDtlByOperateTranDtlRID(
            GetRollTranDtlByOperateTranDtlRIDRt pRt);
        GetOperateGameSiteLstRp OP_GetOperateGameSiteLst();
        GetOperateGameSiteLstRp OP_GetOperateGameSiteLstNotAsync();
        Task<GetOperateGameSiteLstRp> OP_GetOperateAvailableGameSiteLst(GetOperateAvailableGameSiteLstRt pRt);
        Task<OnlyMsgRp> OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt);
        Task<SetProcessOperatingApprovalRp> SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt);
        Task<GetOperateTranDtl_PLACERp> GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt);
        Task<SetOperateTranDtlPhotoRp> SetOperateTranDtlPhoto(SetOperateTranDtlPhotoRt pRt);

        Task<GetOperateTranStaffRp> GetOperateTranStaff(GetOperateTranStaffRt pRt);
        GetOperateTranStaffRp GetOperateTranStaffForOperateTran(GetOperateTranStaffRt pRt);
        Task<SetOperateTranStaffRp> SetOperateTranStaff(SetOperateTranStaffRt pRt);
        Task<OP_GetAllShiftUserRp> OP_GetAllShiftUser(OP_GetAllShiftUserRt pRt);
        Task<OP_GetShiftUser_OperateFollowRp> OP_GetShiftUser_OperateFollow(OP_GetShiftUser_OperateFollowRt pRt);
        Task<GetDetectFaceRp> GetDetectFace(GetDetectFaceRt pRt);
        Task<GetIdentifyFaceRp> GetIdentifyFace(GetIdentifyFaceRt pRt);
        Task<OnlyMsgRp> SetOperateTranFace(SetOperateTranFaceRt pRt);
        OnlyMsgRp DeleteFacePhoto(DeleteFacePhotoRt pRt);
        Task<GetOperateTranDtl_ByCustomerRIDRp> GetOperateTranDtl_ByCustomerRID(GetOperateTranDtl_ByCustomerRIDRt pRt);
        Task<SetOperateTranSectionRp> SetOperateTranSection(SetOperateTranSectionRt pRt);
        Task<GetOperateTranSeqSectionSiteRp> GetOperateTranSeqSectionSite(GetOperateTranSeqSectionSiteRt pRt);
        Task<GetIdentifyFaceRp> GetOperateTranCustInfo(GetDetectFaceRt pRt);
        Task<GetOperateTranDtl_ByCustomerListRp> GetOperateTranDtl_ByCustomerList(GetOperateTranDtl_ByCustomerListRt pRt);

        Task<GetOperateLoacationGrpLstRp> OP_GetValue_GetOperateLoacationGrpLst(OP_GetValue_GetOperateLocationGrpLstRt pRt);
        Task<GetOperateLoacationGrpDtlRp> GetOperateLoacationGrpDtl(GetOperateLocationMappingRt pRt);
        Task<OnlyMsgRp> OP_SetOperateLocationGrp(OP_SetOperateLocationGrpRt pRt);

        Task<OnlyMsgRp> SetOperateGameSite(OP_SetOperateLocationGrpRt pRt, SetOperateLocationMappingRt pMappingRt);
        Task<OnlyMsgRp> SetOperateLocationMapping(SetOperateLocationMappingRt pRt);
        Task<CheckOperateGameSiteRp> CheckOperateGameSite(CheckOperateGameSiteRt pRt);
        Task<GetShiftUser_SameOperateRp> GetShiftUser_SameOperate(GetShiftUser_SameOperateRt pRt);
        Task<GetOperateTranSectionTempRp> GetOperateTranSectionTemp(GetOperateTranSectionTempRt pRt);
        GetOperateTranSectionTempForCheckRp GetOperateTranSectionTempForCheck(GetOperateTranSectionTempForCheckRt pRt);

        Task<GetDocumentByRowIDRp> GetDocumentByRowID(GetDocumentByRowIDRt pRt);
        Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt);
        SetDocumentRp SetDocument(SetDocumentRt pRt);
        Task<GetCustomerRp> GetCustomerAsync(GetCustomerRt pRt);
        Task<GetCustomerFilterRp> GetCustomerFilterAsync(GetCustomerFilterRt pRt);
        Task<SetCustomerRp> SetCustomerAsync(SetCustomerRt pRt);
        Task<GetOperateTranDtlCapitalRp> GetOperateTranDtlCapitalAsync(GetOperateTranDtlCapitalRt pRt);
        Task<GetSMSOperateCustStatusRp> GetSMSOperateCustStatusAsync(GetSMSOperateCustStatusRt pRt);
        GetOperateTranComp_ResendRp GetOperateTranComp_Resend(GetOperateTranComp_ResendRt pRt);
        Task<GetOperateCustPhotoByDocumentRp> GetOperateCustPhotoByDocument(GetOperateCustPhotoByDocumentRt pRt);

        Task<OnlyMsgRp> SetOperateTranCustFace(SetOperateTranCustFaceRt pRt);
        Task<GetCustomerMappingByCustRIDRp> GetCustomerMappingByCustRID(GetCustomerMappingByCustRIDRt pRt);

        Task<GetCustomerMappingLstRp> GetCustomerMappingLst(GetCustomerMappingLstRt pRt);
        Task<OnlyMsgRp> SetCustomerMapping(SetCustomerMappingRt pRt);
        Task<GetFollowStaffLstRp> GetFollowStaffLst(GetFollowStaffLstRt pRt);
        Task<GetOperateTranFollowLstRp> GetOperateTranFollowLst(GetOperateTranFollowLstRt pRt);
    }
}