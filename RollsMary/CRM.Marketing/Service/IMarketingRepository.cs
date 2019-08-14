using CRM.Marketing.MarketingService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Marketing.Service {
    public interface IMarketingRepository {
        #region 約會管理
        GetContactTranLstRp GetContactTranLst(GetContactTranLstRt pRt);
        Task<GetContactTranLstRp> GetContactTranLstAsync(GetContactTranLstRt pRt);
        GetContactTranRp GetContactTran(GetContactTranRt pRt);
        Task<GetContactTranRp> GetContactTranAsync(GetContactTranRt pRt);
        SetContactTranRp SetContactTran(SetContactTranRt pRt);
        Task<SetContactTranRp> SetContactTranAsync(SetContactTranRt pRt);
        GetContactTranUsrRp GetContactTranUsr(GetContactTranUsrRt pRt);
        Task<GetContactTranUsrRp> GetContactTranUsrAsync(GetContactTranUsrRt pRt);
        GetContactTranParticipantRp GetContactTranParticipant(GetContactTranParticipantRt pRt);
        Task<GetContactTranParticipantRp> GetContactTranParticipantAsync(GetContactTranParticipantRt pRt);
        GetContactTranUsrLstRp GetContactTranUsrLst(GetContactTranUsrLstRt pRt);
        Task<GetContactTranUsrLstRp> GetContactTranUsrLstAsync(GetContactTranUsrLstRt pRt);
        GetContactTranParticipantLstRp GetContactTranParticipantLst(GetContactTranParticipantLstRt pRt);
        Task<GetContactTranParticipantLstRp> GetContactTranParticipantLstAsync(GetContactTranParticipantLstRt pRt);
        SetContactTranParticipantRp SetContactTranParticipant(SetContactTranParticipantRt pRt);
        Task<SetContactTranParticipantRp> SetContactTranParticipantAsync(SetContactTranParticipantRt pRt);
        SetContactTranUsrRp SetContactTranUsr(SetContactTranUsrRt pRt);
        Task<SetContactTranUsrRp> SetContactTranUsrAsync(SetContactTranUsrRt pRt);
        GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt);
        Task<GetDocumentByRefTableRp> GetDocumentByRefTableAsync(GetDocumentByRefTableRt pRt);
        GetAdviceRefNoLstRp GetAdviceRefNoLst();
        #endregion

        #region 節目管理
        GetCorpEventLstRp GetCorpEventLst(GetCorpEventLstRt pRt);

        Task<GetCorpEventRp> GetCorpEventAsync(GetCorpEventRt pRt);
        Task<GetCorpEventAgentLstRp> GetCorpEventAgentLstAsync(GetCorpEventAgentLstRt pRt);
        Task<GetCorpEventGuestLstRp> GetCorpEventGuestLstAsync(GetCorpEventGuestLstRt pRt);
        Task<GetCorpEventAgentRp> GetCorpEventAgentAsync(GetCorpEventAgentRt pRt);
        Task<GetCorpEventGuestRp> GetCorpEventGuestAsync(GetCorpEventGuestRt pRt);

        SetCorpEventRp SetCorpEvent(SetCorpEventRt pRt, ActionType pType);
        SetCorpEventAgentRp SetCorpEventAgent(SetCorpEventAgentRt pRt, ActionType pType);
        SetCorpEventGuestRp SetCorpEventGuest(SetCorpEventGuestRt pRt, ActionType pType);
        GetAgentLstByAngentCodeLstRp GetAgentLstByAngentCodeLst(GetAgentLstByAngentCodeLstRt pRt);

        SetCorpEventImportRp SetCorpEventImport(SetCorpEventImportRt pRt);

        GetCorpEventReportRp GetCorpEventReport(GetCorpEventReportRt pRt);
        #endregion

        #region "送禮/特批"
        GetGiftLstRp GetGiftLst(GetGiftLstRt pRt);
        Task<GetGiftLstRp> GetGiftLstAsync(GetGiftLstRt pRt);
        GetGiftRp GetGift(GetGiftRt pRt);
        Task<GetGiftRp> GetGiftAsync(GetGiftRt pRt);
        GetRoomBookingRefNoForMarketingRp GetRoomBookingRefNoForMarketing(GetRoomBookingRefNoForMarketingRt pRt);
        SetGiftRp SetGift(SetGiftRt pRt);
        Task<SetGiftRp> SetGiftAsync(SetGiftRt pRt);
        GetRptGiftRp GetRptGift(GetRptGiftRt pRt);
        #endregion

        #region 喜好選項管理
        GetPreferenceOptionsLstRp GetPreferenceOptionsLst(GetPreferenceOptionsLstRt pRt);
        GetPreferenceOptionsRp GetPreferenceOptions(GetPreferenceOptionsRt pRt);

        SetPreferenceOptionsRp SetPreferenceOptions(SetPreferenceOptionsRt pRt);
        #endregion

        #region 客戶喜好調查表
        GetAgentPreferenceByRefTableRp GetAgentPreferenceByRefTable(GetAgentPreferenceByRefTableRt pRt);

        SetAgentPreferenceRp SetAgentPreference(SetAgentPreferenceRt pRt);

        GetAgentPersonByAgentCodeInLstRp GetAgentPersonByAgentCodeInLst(GetAgentPersonByAgentCodeInLstRt pRt);

        #endregion

        #region 推廣訊息
        GetPromotionSMSAgentLstRp GetPromotionSMSAgentLst(GetPromotionSMSAgentLstRt pRt);
        GetPromotionSMSAgentByAgentCodeLstRp GetPromotionSMSAgentByAgentCodeLst(GetPromotionSMSAgentByAgentCodeLstRt pRt);
        #endregion

        #region Document
        SetDocumentRp SetDocument(SetDocumentRt pSetDocumentRt);
        Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pSetDocumentRt);
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pGetDocumentByRowIDRt);
        #endregion

        #region 工作日誌
        GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt GetTaskSheetLst_BaseRt);
        Task<GetTaskSheetLst_BaseRp> GetTaskSheetLst_BaseAsync(GetTaskSheetLst_BaseRt GetTaskSheetLst_BaseRt);
        #endregion

        #region User Maser
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion

        #region 活動代碼
        GetEventCodeListRp GetEventCodeList(GetEventCodeListRt pRt);
        #endregion
    }

}
