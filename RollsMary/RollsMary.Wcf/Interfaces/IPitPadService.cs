using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Data.RequestModels.PitPad;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.PitPad;
using System.Collections.Generic;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IPitPadService" in both code and config file together.
    [ServiceContract]
    public interface IPitPadService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFloorPlan")]
        GetFloorPlanRp GetFloorPlan(GetFloorPlanRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSysTable")]
        GetSysTableRp GetSysTable();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUp")]
        GetLookUpRp GetLookUp();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UserLogin")]
        LoginRp UserLogin(UserLoginRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByCategoryType")]
        GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFloorPlanSeat")]
        SetFloorPlanSeatRp SetFloorPlanSeat(SetFloorPlanSeatRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLoss")]
        GetCustWinLossRp GetCustWinLoss(GetCustWinLossRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLoss")]
        GetLoginInfoRp GetLoginInfo(GetLoginInfoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompTable")]
        GetCompTableRp GetCompTable(GetCompTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrList")]
        GetCurrListRp GetCurrList(GetCurrListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipList")]
        GetChipListRp GetChipList(GetChipListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUByRollTranNo_PLACE")]
        GetIOUByRollTranNo_PLACERp GetIOUByRollTranNo_PLACE(GetIOUByRollTranNo_PLACERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl")]
        GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranAgent")]
        GetBPlayTranAgentRp GetBPlayTranAgent(GetBPlayTranAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerUC")]
        GetCustomerUCRp GetCustomerUC(GetCustomerUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossRemark")]
        GetCustWinLossRemarkRp GetCustWinLossRemark(GetCustWinLossRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomer")]
        GetCustomerRp GetCustomer(GetCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLoss")]
        SetCustWinLossRp SetCustWinLoss(SetCustWinLossRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossStaff")]
        GetCustWinLossStaffRp GetCustWinLossStaff(GetCustWinLossStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossStaff")]
        SetCustWinLossStaffRp SetCustWinLossStaff(SetCustWinLossStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranInForPlaceByCage")]
        GetRollTranInForPlaceByCageRp GetRollTranInForPlaceByCage(GetRollTranInForPlaceByCageRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlByTran")]
        //GetRollTranDtlByTranRp GetRollTranDtlByTran(GetRollTranDtlByTranRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompany_UserControl")]
        GetCompany_UserControlRp GetCompany_UserControl();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustInfo_Place")]
        GetCustInfo_PlaceRp GetCustInfo_Place(GetCustInfo_PlaceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CalWinLossAmt")]
        decimal CalWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, GetRemarkRp pCapitalRemarkChangeList, GetRemarkRp pLeaveRemarkChangeList);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemark")]
        GetRemarkRp GetRemark(GetRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRemarkRp")]
        SetRemarkRp SetRemark(SetRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranByCustomer")]
        GetCustWinLossTranByCustomerRp GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalLeaveAmt")]
        GetCapitalLeaveAmtRp GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, decimal pCapitalRemarkAmt, decimal pLeaveRemarkAmt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTable_Maroon")]
        GetTable_MaroonRp GetTable_Maroon(GetTable_MaroonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossReadingInfo")]
        GetCustWinLossReadingInfoRp GetCustWinLossReadingInfo(GetCustWinLossReadingInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossReading")]
        GetCustWinLossReadingRp GetCustWinLossReading(GetCustWinLossReadingRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossReading")]
        SetCustWinLossReadingRp SetCustWinLossReading(SetCustWinLossReadingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckCustWinLossSeat")]
        CheckCustWinLossSeatRp CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemark_InReading_PLACE")]
        GetRemark_InReading_PLACERp GetRemark_InReading_PLACE(GetRemark_InReading_PLACERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByAgentCodeUC")]
        GetAgentByAgentCodeUCRp GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossTranForTable")]
        SetCustWinLossTranForTableRp SetCustWinLossTranForTable(SetCustWinLossTranForTableRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossTableStaff")]
        SetCustWinLossTableStaffRp SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossTableStaff_ShifCut")]
        SetCustWinLossTableStaff_ShifCutRp SetCustWinLossTableStaff_ShifCut(SetCustWinLossTableStaff_ShifCutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTableStaff_ShifCut")]
        GetCustWinLossTableStaff_ShifCutRp GetCustWinLossTableStaff_ShifCut(GetCustWinLossTableStaff_ShifCutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetQuickTranRequestByRowID")]
        GetQuickTranRequestByRowIDRp GetQuickTranRequestByRowID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetQuickTranRequestByStaff")]
        GetQuickTranRequestByStaffRp GetQuickTranRequestByStaff(GetQuickTranRequestByStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQuickTranRequest")]
        SetQuickTranRequestRp SetQuickTranRequest(SetQuickTranRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentBySPNameAndParam")]
        SUNCRM_GetAgentRp GetAgentBySPNameAndParam(string spName, string[] param);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQuickTranRequestWithLoginUsr")]
        SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUserEnquiryLog")]
        SetUserEnquiryLogRp SetUserEnquiryLog(SetUserEnquiryLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossDtl_Draft")]
        GetCustWinLossDtl_DraftRp GetCustWinLossDtl_Draft(GetCustWinLossDtl_DraftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossDtl_Draft")]
        SetCustWinLossDtl_DraftRp SetCustWinLossDtl_Draft(SetCustWinLossDtl_DraftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIpadCrashLog")]
        void SetIpadCrashLog(SetIpadCrashLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckNetwork")]
        string CheckNetwork();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVersion")]
        GetVersionRp GetVersion(GetVersionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentQRCode")]
        GetAgentQRCodeRp GetAgentQRCode(string wAgentCode, string wCName, string wMemberCardNo);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMDContactNotes")]
        ResponseModels.SetBaseRp SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranInForPlaceByCageV2")]
        GetRollTranInForPlaceByCageV2Rp GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeRatio")]
        GetAgentTypeRatioRp GetAgentTypeRatio(GetAgentTypeRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesByRollTranNo")]
        GetMDContactNotesByRollTranNoRp GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByKey")]
        GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesDtlLst")]
        GetMDContactNotesDtlLstRp GetMDContactNotesDtlLst(GetMDContactNotesDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossIPadTableAmt")]
        GetCustWinLossIPadTableAmtRp GetCustWinLossIPadTableAmt(GetCustWinLossIPadTableAmtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleFunctionList")]
        GetRoleFunctionList_ByTypeRp GetRoleFunctionList(GetRoleFunctionList_ByTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_PitPad")]
        GetAgentSummary_PitPadRp GetAgentSummary_PitPad(GetAgentSummary_PitPadRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_AgentAuth_PitPad")]
        GetAgentSummary_AgentAuth_PitPadRp GetAgentSummary_AgentAuth_PitPad(GetAgentSummary_AgentAuth_PitPadRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIdentityLst")]
        GetAgentIdentityLstRp GetAgentIdentityLst(GetAgentIdentityLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollow")]
        GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowDtl_ByAgentCodeIn")]
        GetAgentFollowDtl_ByAgentCodeInRp GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRelation_Display")]
        GetAgentRelation_DisplayRp GetAgentRelation_Display(GetAgentRelation_DisplayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLevel_PitPad")]
        GetAgentLevel_PitPadRp GetAgentLevel_PitPad(GetAgentLevel_PitPadRt pRt);

        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOpenTranRequest")]
        SetBaseRp SetOpenTranRequest(SetOpenTranRequestRt pRt);

        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckActionAuthority")]
        GetCheckActionAuthorityRp GetCheckActionAuthority(GetCheckActionAuthorityRt pRt);
    }
}
