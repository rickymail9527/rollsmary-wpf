using System.Collections.Generic;
using System.ServiceModel;
using System.ServiceModel.Web;
using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Data.RequestModels.Place;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Place;

namespace RollsMary.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IPlaceService" in both code and config file together.
    [ServiceContract]
    public interface IPlaceService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranByComp")]
        GetCustWinLossTranByCompRp GetCustWinLossTranByComp(GetCustWinLossTranByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranInForPlaceByCage")]
        GetRollTranInForPlaceByCageRp GetRollTranInForPlaceByCage(GetRollTranInForPlaceByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlByTran")]
        GetRollTranDtlByTranRp GetRollTranDtlByTran(GetRollTranDtlByTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOU")]
        GetIOURp GetIOU(GetIOURt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompTable")]
        GetCompTableRp GetCompTable(GetCompTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomer")]
        GetCustomerRp GetCustomer(GetCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLoss")]
        GetCustWinLossRp GetCustWinLoss(GetCustWinLossRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLoss")]
        SetCustWinLossRp SetCustWinLoss(SetCustWinLossRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPlaceShift")]
        SetPlaceShiftRp SetPlaceShift(SetPlaceShiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPlaceShift")]
        GetPlaceShiftRp GetPlaceShift(GetPlaceShiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPlaceQuitRollTran")]
        SetPlaceQuitRollTranRp SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollTranSMSStatus")]
        SetRollTranSMSStatusRp SetRollTranSMSStatus(SetRollTranSMSStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSMSTableRoll")]
        SetSMSTableRollRp SetSMSTableRoll(SetSMSTableRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossRemark")]
        GetCustWinLossRemarkRp GetCustWinLossRemark(GetCustWinLossRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTableStatus")]
        GetTableStatusRp GetTableStatus(GetTableStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTableSummary")]
        GetTableSummaryRp GetTableSummary(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTable")]
        GetTableRp GetTable(GetTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTableDtl_ByRowId")]
        GetTableDtl_ByRowIdRp GetTableDtl_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTableDtl_ByTableCodeIn")]
        GetTableDtl_ByTableCodeInRp GetTableDtl_ByTableCodeIn(GetTableDtl_ByTableCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl")]
        GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCapitalRemark")]
        SetRemarkRp SetCapitalRemark(SetRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLeaveRemark")]
        SetRemarkRp SetLeaveRemark(SetRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFloorPlan")]
        GetFloorPlanRp GetFloorPlan(GetFloorPlanRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFloorPlan")]
        SetFloorPlanRp SetFloorPlan(SetFloorPlanRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFloorPlanSeat")]
        SetFloorPlanSeatRp SetFloorPlanSeat(SetFloorPlanSeatRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTableTran")]
        string SetTableTran(SetTableTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemark")]
        GetRemarkRp GetRemark(GetRemarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerByAgentCodeIn")]
        GetCustomerByAgentCodeInRp GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranAgent")]
        GetBPlayTranAgentRp GetBPlayTranAgent(GetBPlayTranAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTable_ByRowId")]
        GetTable_ByRowIdRp GetTable_ByRowId(Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTable")]
        ResponseModels.OnlyMsgRp SetTable(SetTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTableSummary_ByCompNo")]
        GetTableSummary_ByCompNoRp GetTableSummary_ByCompNo(Data.RequestModels.GetByRowIdRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTableSummary_ByCompNo")]
        GetSysTable_ByItemCode_PlaceRp GetSysTable_ByItemCode_Place(string pItemCode);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetMCustomerTelbLogBySessionID")]
        GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUByRollTranNo_PLACE")]
        GetIOUByRollTranNo_PLACERp GetIOUByRollTranNo_PLACE(GetIOUByRollTranNo_PLACERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustTotalWinLossByRollTranNo_PLACE")]
        GetCustTotalWinLossByRollTranNo_PLACERp GetCustTotalWinLossByRollTranNo_PLACE(GetCustTotalWinLossByRollTranNo_PLACERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckPlaceShift")]
        CheckPlaceShiftRp CheckPlaceShift(CheckPlaceShiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl_PLACE")]
        GetOperateTranDtl_PLACERp GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl_PLACE_Cnt")]
        GetOperateTranDtl_PLACE_CntRp GetOperateTranDtl_PLACE_Cnt(GetOperateTranDtl_PLACE_CntRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessOperatingApproval")]
        SetProcessOperatingApprovalRp SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranByCustomer")]
        GetCustWinLossTranByCustomerRp GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerCountTelebetTran")]
        GetCustomerCountTelebetTranRp GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPlaceNotifyTranLst")]
        GetPlaceNotifyTranLstRp GetPlaceNotifyTranLst(GetPlaceNotifyTranLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPlaceNotifyTranMDLst")]
        GetPlaceNotifyTranMDLstRp GetPlaceNotifyTranMDLst(GetPlaceNotifyTranLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPlaceNotifyTran")]
        SetPlaceNotifyTranRp SetPlaceNotifyTran(SetPlaceNotifyTranRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftUser_PlaceFollow")]
        GetShiftUser_PlaceFollowRp GetShiftUser_PlaceFollow(GetShiftUser_PlaceFollowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllShiftUser_Place")]
        GetAllShiftUser_PlaceRp GetAllShiftUser_Place(GetAllShiftUser_PlaceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompWinLossTran")]
        GetCompWinLossTranRp GetCompWinLossTran(GetCompWinLossTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompWinLossTranDtl_ByCompWLTranRID")]
        GetCompWinLossTranDtl_ByCompWLTranRIDRp GetCompWinLossTranDtl_ByCompWLTranRID(GetCompWinLossTranDtl_ByCompWLTranRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompWinLossTranDtl")]
        string SetCompWinLossTranDtl(SetCompWinLossTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalLeaveAmt")]
        string GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, ref decimal pCapitalRemarkAmt, ref decimal pLeaveRemarkAmt, ref decimal pCapitalCashAmt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWinLossAmt")]
        string GetWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, ref decimal winLossAmt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLastPlaceShift")]
        GetLastPlaceShiftRp GetLastPlaceShift(GetLastPlaceShiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckCustWinLossSeat")]
        CheckCustWinLossSeatRp CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateAgentTypeRatio")]
        string UpdateAgentTypeRatio(UpdateAgentTypeRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessCustExternalRoll")]
        SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        ResponseModels.SetBaseRp SetSysTable(SetSysTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossRelated")]
        GetCustWinLossRelatedRp GetCustWinLossRelated(long pRowID);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSCustWinLossRemark")]
        GetSMSCustWinLossRemarkRp GetSMSCustWinLossRemark(long pCustWinLossTranRID);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompWinLossTranRatio")]
        string SetCompWinLossTranRatio(SetCompWinLossTranRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompWinLossTranRatio")]
        GetCompWinLossTranRatioRp GetCompWinLossTranRatio(GetCompWinLossTranRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesLst")]
        GetMDContactNotesLstRp GetMDContactNotesLst(GetMDContactNotesLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesDtlLst")]
        GetMDContactNotesDtlLstRp GetMDContactNotesDtlLst(GetMDContactNotesDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetMDContactNotes")]
        ResponseModels.SetBaseRp SetMDContactNotes(SetMDContactNotesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQuickTranRequest")]
        SetQuickTranRequestRp SetQuickTranRequest(SetQuickTranRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQuickTranRequestWithLoginUsr")]
        SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTableStaffLst")]
        GetCustWinLossTableStaffLstRp GetCustWinLossTableStaffLst(GetCustWinLossTableStaffLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranByCompV2")]
        GetCustWinLossTranByCompV2Rp GetCustWinLossTranByCompV2(GetCustWinLossTranByCompV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranInForPlaceByCageV2")]
        GetRollTranInForPlaceByCageV2Rp GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerMemberClub_Company")]
        GetCustomerMemberClub_CompanyRp GetCustomerMemberClub_Company(GetCustomerMemberClub_CompanyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustWinLossTableStaff")]
        SetCustWinLossTableStaffRp SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateCustWinLossRemark_CopyAll")]
        ResponseModels.SetBaseRp UpdateCustWinLossRemark_CopyAll(UpdateCustWinLossRemark_CopyAllRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMDContactNotes")]
        ResponseModels.SetBaseRp SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTripDtlByTran")]
        GetAgentTripDtlByTranRp GetAgentTripDtlByTran(GetAgentTripDtlByTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranPlaceAgentPhoto")]
        GetRollTranPlaceAgentPhotoRp GetRollTranPlaceAgentPhoto(GetRollTranInForPlaceByCageV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranDtlByTranV2")]
        GetRollTranDtlByTranV2Rp GetRollTranDtlByTranV2(GetRollTranDtlByTranV2Rt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTripListByRollInTime")]
        GetAgentTripListByRollInTimeRp GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/")]
        ResponseModels.SetBaseRp SetProcessTrip(SetProcessTripRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessWinLoss_MDTravelMeetUp")]
        ResponseModels.SetBaseRp SetProcessWinLoss_MDTravelMeetUp(SetProcessWinLoss_MDTravelMeetUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesByRollTranNo")]
        GetMDContactNotesByRollTranNoRp GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesByRefRID")]
        GetMDContactNotesByRefRIDRp GetMDContactNotesByRefRID(GetMDContactNotesByRefRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDBossPhoto_ByAgentCodeIn")]
        GetMDBossPhoto_ByAgentCodeInRp GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranLog")]
        GetCustWinLossTranLogRp GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowTeamMember_ByAgentCodeIn")]
        GetFollowTeamMember_ByAgentCodeInRp GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]

        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTran_MDAgentType")]
        GetCustWinLossTran_MDAgentTypeRp GetCustWinLossTran_MDAgentType(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeRatio")]
        GetAgentTypeRatioRp GetAgentTypeRatio(GetAgentTypeRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByKey")]
        GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgent")]
        SetAgentRp SetAgent(SetAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthByCodeIn")]
        GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByGuid")]
        GetDocumentByGuidRp GetDocumentByGuid(GetDocumentByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowMD_ByAgentCodeIn")]
        GetAgentFollowMD_ByAgentCodeInRp GetAgentFollowMD_ByAgentCodeIn(GetAgentFollowMD_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSCustWinLossTrip")]
        GetSMSCustWinLossTripRp GetSMSCustWinLossTrip(GetSMSCustWinLossTripRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/Add_ErrorLog")]
        void Add_ErrorLog(Add_ErrorLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOpenTranRequestLst")]
        GetOpenTranRequestLstRp GetOpenTranRequestLst(GetOpenTranRequestLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOpenTranRequestDtlLst")]
        GetOpenTranRequestDtlLstRp GetOpenTranRequestDtlLst(GetOpenTranRequestDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOpenTranRequest")]
        GetOpenTranRequestRp GetOpenTranRequest(GetOpenTranRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOpenTranRequest")]
        SetOpenTranRequestRp SetOpenTranRequest(SetOpenTranRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDContactNotesAgentTypeRatio")]
        GetMDContactNotesAgentTypeRatioRp GetMDContactNotesAgentTypeRatio(GetMDContactNotesAgentTypeRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitGamingInfoTotalAmt")]
        GetPitGamingInfoTotalAmtRp GetPitGamingInfoTotalAmt(GetPitGamingInfoTotalAmtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallCreateLiveGameAdmission")]
        CallCreateLiveGameAdmissionRp CallCreateLiveGameAdmission(CallCreateLiveGameAdmissionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetCompSet")]
        GetTelebetCompSetRp GetTelebetCompSet(GetTelebetCompSetRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFinanceAppsCageInfo")]
        GetFinanceAppsCageInfoRp GetFinanceAppsCageInfo(GetFinanceAppsCageInfoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFinanceAppsCageInfo")]
        SetFinanceAppsCageInfoRp SetFinanceAppsCageInfo(SetFinanceAppsCageInfoRt pRt);
        
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFinanceAppsCage_ByRowId")]
        GetFinanceAppsCage_ByRowIdRp GetFinanceAppsCage_ByRowId(Data.RequestModels.GetByRowIdRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUpItemListByTypes")]
       RollsMary.Wcf.ResponseModels.Base.GetLookUpItemListByTypesRp GetLookUpItemListByTypes(RollsMary.Data.RequestModels.Base.GetLookUpItemListByTypesRt pRt);

    }
}
