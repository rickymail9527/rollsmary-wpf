using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using RollsMary.Place.PlaceService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Model;

namespace RollsMary.Place.Service {
    public interface IPlaceRepository {
        Task<GetCustWinLossTranByCompRp> GetCustWinLossTranByComp(string pLocation, string pLocationGrp, int? pCompNo, string pCageCodeIn, string pLineGrp, DateTime pDate, string pCurrCode, int pPageSize, int pPageNum);

        Task<GetRollTranInForPlaceByCageRp> GetRollTranInForPlaceByCage(int? pCompNo, string pCageCodeIn, string pLineGrp, string pShowOffline, DateTime? pDate, int pPageSize, int pPageNum);

        Task<GetRollTranDtlByTranRp> GetRollTranDtlByTran(string pTranNo, int pPageSize, int pPageNum);

        Task<GetIOURp> GetIOU(int? pCompNo, string pAgentCodeIn, string pRollTranNo, DateTime? pStartDateTime, string pCurrCode, string pCurrCodeAvailable);

        Task<GetTableSummaryRp> GetTableSummary();

        Task<GetCustWinLossRp> GetCustWinLoss(long pRowID, string pLineGrp, string pCurrCode, int pPageSize, int pPageNum);

        Task<SetCustWinLossRp> SetCustWinLoss(GetCustWinLoss_PLACEResult pData, char pSPActionType);

        Task<SetPlaceShiftRp> SetPlaceShift(int pCompNo, string pCageCodeIn, long pUpdBy);

        Task<GetPlaceShiftRp> GetPlaceShift(int pCompNo, string pCageCodeIn, int pPageSize, int pPageNum);

        Task<GetCustomerRp> GetCustomer(string pAgentCodeIn, string pRollTranNo, string pCustName, string pGroup, char pStatus, int pPageSize, int pPageNum);

        Task<GetCompTableRp> GetCompTable(int pCompNo, string pCageCodeIn, string pStatus, int pPageSize, int pPageNum);

        Task<GetCustWinLossRemarkRp> GetCustWinLossRemark(long pTranRID, int pPageSize, int pPageNum);

        Task<GetTableStatusRp> GetTableStatus();

        Task<GetFloorPlanRp> GetFloorPlan(int pCompNo, string pCageCodeIn, string pType, string pSeatType, bool pIsShowPlaceSeat, int pPageSize, int pPageNum);

        Task<SetFloorPlanRp> SetFloorPlan(List<GetFloorPlanResult> pDataList);

        Task<SetFloorPlanSeatRp> SetFloorPlanSeat(List<FloorPlanSeatModel> pDataList);

        Task<GetTableRp> GetTable(int pCompNo, string pCageCodeIn, string pTableCName, string pRoomCName, string pStatus, int pPageSize, int pPageNum);

        Task<GetTableDtl_ByRowIdRp> GetTableDtl_ByRowId(long rowid);

        Task<GetCustWinLossTran_MDAgentTypeRp> GetCustWinLossTran_MDAgentType(long rowid);

        Task<GetTableDtl_ByTableCodeInRp> GetTableDtl_ByTableCodeIn(string pTableCodeIn, int pPageSize, int pPageNum);

        SetRemarkRp SetCapitalRemark(List<GetRemark_PLACEResult> pDataList, string pCapitalRemarkID);

        SetRemarkRp SetLeaveRemark(List<GetRemark_PLACEResult> pDataList, string pLeaveRemarkID);

        Task<SetRemarkRp> SetCapitalRemarkAsync(List<GetRemark_PLACEResult> pDataList, string pCapitalRemarkID);

        Task<SetRemarkRp> SetLeaveRemarkAsync(List<GetRemark_PLACEResult> pDataList, string pLeaveRemarkID);

        Task<string> SetTableTran(GetTableDtl_ByRowIdResult pData, ActionType pActionType);

        Task<GetRemarkRp> GetRemarkAsync(long? pCustWinLossTranRID, string pRemarkType, string pInputType, int pPageSize, int pPageNum);

        GetRemarkRp GetRemark(long? pCustWinLossTranRID, string pRemarkType, string pInputType, int pPageSize, int pPageNum);

        Task<GetCustomerByAgentCodeInRp> GetCustomerByAgentCodeIn(string pAgentCodeIn, string pRollTranNo, string pGroup, int pPageSize, int pPageNum);

        Task<GetBPlayTranDtlRp> GetBPlayTranDtl(string pAgentCodeIn, string pBPlayTranRefNo, int pPageSize, int pPageNum);

        Task<GetBPlayTranAgentRp> GetBPlayTranAgent(string pAgentCodeIn, long pTranRID, int pPageSize, int pPageNum);

        Task<SetPlaceQuitRollTranRp> SetPlaceQuitRollTran(string pRollTranTranNo, decimal? pCustWinLoss, long? pUpdBy);

        Task<SetRollTranSMSStatusRp> SetRollTranSMSStatus(long? pRollTranRid);

        Task<SetSMSTableRollRp> SetSMSTableRoll(string pAgentCodeIn, string pCurrCode, string pRefNoBPlay, long pRollTranRID, List<GetIOU_PLACEResult> pIOUList, string pExcludeAgent, string pRollTranNo);

        Task<GetTable_ByRowIdRp> GetTable_ByRowId(GetByRowIdRt pRt);

        Task<OnlyMsgRp> SetTable(SetTableRt pRt);

        Task<GetTableSummary_ByCompNoRp> GetTableSummary_ByCompNo(GetByRowIdRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);

        GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt);

        Task<GetIOUByRollTranNo_PLACERp> GetIOUByRollTranNo_PLACE(string pRollTranNo);

        GetCustTotalWinLossByRollTranNo_PLACERp GetCustTotalWinLossByRollTranNo_PLACE(string pRollTranNo);

        CheckPlaceShiftRp CheckPlaceShift(CheckPlaceShiftRt pRt);

        Task<GetOperateTranDtl_PLACERp> GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt);

        Task<GetOperateTranDtl_PLACE_CntRp> GetOperateTranDtl_PLACE_Cnt(GetOperateTranDtl_PLACE_CntRt pRt);

        Task<SetProcessOperatingApprovalRp> SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt);

        Task<GetCustWinLossTranByCustomerRp> GetCustWinLossTranByCustomerAsync(GetCustWinLossTranByCustomerRt pRt);

        GetCustWinLossTranByCustomerRp GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt);

        Task<GetCustomerCountTelebetTranRp> GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt);

        Task<GetPlaceNotifyTranLstRp> GetPlaceNotifyTranLst(GetPlaceNotifyTranLstRt pRt);
        Task<GetPlaceNotifyTranMDLstRp> GetPlaceNotifyTranMDLst(GetPlaceNotifyTranLstRt pRt);
        Task<SetPlaceNotifyTranRp> SetPlaceNotifyTran(SetPlaceNotifyTranRt pRt);

        Task<GetCustWinLossStaffRp> GetCustWinLossStaffAsync(GetCustWinLossStaffRt pRt);

        GetCustWinLossStaffRp GetCustWinLossStaff(GetCustWinLossStaffRt pRt);

        Task<SetCustWinLossStaffRp> SetCustWinLossStaff(SetCustWinLossStaffRt pRt);

        Task<GetShiftUser_PlaceFollowRp> GetShiftUser_PlaceFollow(GetShiftUser_PlaceFollowRt pRt);

        Task<GetAllShiftUser_PlaceRp> GetAllShiftUser_Place(GetAllShiftUser_PlaceRt pRt);

        Task<GetCompWinLossTranRp> GetCompWinLossTranAsync(GetCompWinLossTranRt pRt);

        Task<GetCompWinLossTranDtl_ByCompWLTranRIDRp> GetCompWinLossTranDtl_ByCompWLTranRIDAsync(GetCompWinLossTranDtl_ByCompWLTranRIDRt pRt);

        Task<string> SetCompWinLossTranDtlAsync(SetCompWinLossTranDtlRt pRt);

        string GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, ref decimal pCapitalRemarkAmt, ref decimal pLeaveRemarkAmt, ref decimal pCapitalCashAmt);

        string GetWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, ref decimal winLossAmt);

        Task<GetLastPlaceShiftRp> GetLastPlaceShiftAsync(GetLastPlaceShiftRt pRt);

        GetLastPlaceShiftRp GetLastPlaceShift(GetLastPlaceShiftRt pRt);

        CheckCustWinLossSeatRp CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt);

        Task<string> UpdateAgentTypeRatioAsync(UpdateAgentTypeRatioRt pRt);

        SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt);
        Task<SetBaseRp> SetSysTable(List<GetSysTable_ByItemCode_PlaceResult> pData, char pActionType);
        GetSysTable_ByItemCode_PlaceRp GetSysTable_ByItemCode_Place(string pItemCode);

        Task<GetCustWinLossRelatedRp> GetCustWinLossRelated(long pRowID);

        Task<GetSMSCustWinLossRemarkRp> GetSMSCustWinLossRemark(long pCustWinLossTranRID);

        Task<GetCompWinLossTranRatioRp> GetCompWinLossTranRatioAsync(GetCompWinLossTranRatioRt pRt);

        Task<string> SetCompWinLossTranRatioAsync(SetCompWinLossTranRatioRt pRt);
        Task<GetMDContactNotesLstRp> GetMDContactNotesLstAsync(GetMDContactNotesLstRt pRt);
        Task<GetMDContactNotesDtlLstRp> GetMDContactNotesDtlLstAsync(GetMDContactNotesDtlLstRt pRt);
        Task<SetBaseRp> SetMDContactNotesAsync(SetMDContactNotesRt pRt);
        Task<SetQuickTranRequestWithLoginUsrRp> SetQuickTranRequestWithLoginUsrAsync(SetQuickTranRequestWithLoginUsrRt pRt);
        Task<GetCustomerMemberClub_CompanyRp> GetCustomerMemberClub_CompanyAsync(GetCustomerMemberClub_CompanyRt pRt);
        Task<GetCustWinLossTableStaffLstRp> GetCustWinLossTableStaffLstAsync(GetCustWinLossTableStaffLstRt pRt);
        Task<SetCustWinLossTableStaffRp> SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt);
        Task<SetBaseRp> UpdateCustWinLossRemark_CopyAll(UpdateCustWinLossRemark_CopyAllRt pRt);
        Task<SetBaseRp> SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt);

        Task<GetRollTranInForPlaceByCageV2Rp> GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt);
        Task<GetCustWinLossTranByCompV2Rp> GetCustWinLossTranByCompV2(GetCustWinLossTranByCompV2Rt pRt);
        Task<GetAgentTripDtlByTranRp> GetAgentTripDtlByTranAsync(GetAgentTripDtlByTranRt pRt);

        Task<GetRollTranPlaceAgentPhotoRp> GetRollTranPlaceAgentPhoto(GetRollTranInForPlaceByCageV2Rt pRt);

        Task<GetRollTranDtlByTranV2Rp> GetRollTranDtlByTranV2(GetRollTranDtlByTranV2Rt pRt);

        Task<GetAgentTripListByRollInTimeRp> GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt);

        Task<SetBaseRp> SetProcessTrip(SetProcessTripRt pRt);
        Task<SetBaseRp> SetProcessWinLoss_MDTravelMeetUp(SetProcessWinLoss_MDTravelMeetUpRt pRt);
        Task<GetMDContactNotesByRollTranNoRp> GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt);
        Task<GetMDContactNotesByRefRIDRp> GetMDContactNotesByRefRID(GetMDContactNotesByRefRIDRt pRt);
        Task<GetMDBossPhoto_ByAgentCodeInRp> GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt);
        Task<GetCustWinLossTranLogRp> GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt);
        Task<GetFollowTeamMember_ByAgentCodeInRp> GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt);
        Task<GetAgentTypeRatioRp> GetAgentTypeRatio(GetAgentTypeRatioRt pRt);
        Task<GetAgent_ByKeyRp> GetAgent_ByKey(long? RowID, string agentCode = null);
        Task<SetAgentRp> SetAgent(List<GetAgent_ByKeyResult> pCustomerData, List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData, List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData, char pActionType);
        Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeInAsync(GetAgentAuthByCodeInRt pRt);
        Task<GetDocumentByGuidRp> GetDocumentByGuidAsync(GetDocumentByGuidRt pRt);
        Task<GetAgentFollowMD_ByAgentCodeInRp> GetAgentFollowMD_ByAgentCodeInAsync(GetAgentFollowMD_ByAgentCodeInRt pRt);
        Task<GetSMSCustWinLossTripRp> GetSMSCustWinLossTripAsync(GetSMSCustWinLossTripRt pRt);
        Task<GetMDContactNotesAgentTypeRatioRp> GetMDContactNotesAgentTypeRatioAsync(GetMDContactNotesAgentTypeRatioRt pRt);
        GetPitGamingInfoTotalAmtRp GetPitGamingInfoTotalAmt(GetPitGamingInfoTotalAmtRt pRt);
        Task<CallCreateLiveGameAdmissionRp> CallCreateLiveGameAdmission(CallCreateLiveGameAdmissionRt pRt);
        GetTelebetCompSetRp GetTelebetCompSet(GetTelebetCompSetRt pRt);
        GetFinanceAppsCageInfoRp GetFinanceAppsCageInfo(GetFinanceAppsCageInfoRt pRt);
        Task<GetFinanceAppsCage_ByRowIdRp> GetFinanceAppsCage_ByRowId(GetByRowIdRt pRt);     
        SetFinanceAppsCageInfoRp SetFinanceAppsCageInfo(SetFinanceAppsCageInfoRt pRt);
        void Add_ErrorLog(Add_ErrorLogRt pRt);



    }
}
