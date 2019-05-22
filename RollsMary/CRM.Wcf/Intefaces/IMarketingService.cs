using CRM.Data.RequestModels.Marketing;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Marketing;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IMarketingService" in both code and config file together.
    [ServiceContract]
    public interface IMarketingService {


        #region ParentChild

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetParentChild")]
        SetParentChildRp SetParentChild(SetParentChildRt pRt, ActionType type);
        #endregion

        #region 工作場所管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounter")]
        SetCounterRp SetCounter(SetCounterRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterDtl")]
        SetCounterDtlRp SetCounterDtl(SetCounterDtlRt pRt, ActionType type);
        #endregion

        #region 場館日誌

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDiary")]
        SetDiaryRp SetDiary(SetDiaryRt pRt, ActionType type);

        #endregion

        #region 交更記錄

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterShift")]
        SetCounterShiftRp SetCounterShift(SetCounterShiftRt pRt, ActionType type);

        #endregion

        #region 部門更期管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptShift")]
        SetDeptShiftRp SetDeptShift(SetDeptShiftRt pRt, ActionType type);
        #endregion

        #region 股東上/下線服務管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentRequestSet")]
        SetAgentRequestSetRp SetAgentRequestSet(SetAgentRequestSetRt pRt, ActionType type);
        #endregion

        #region 戶口會藉部相關資料管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentMembershipInfo")]
        SetAgentMembershipInfoRp SetAgentMembershipInfo(SetAgentMembershipInfoRt pRt, ActionType type);

        #endregion

        #region 工作日誌管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetWorkDiary")]
        SetWorkDiaryRp SetWorkDiary(SetWorkDiaryRt pRt, ActionType type);
        #endregion

        #region 客人/授權人喜好表記錄管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAuthCustHabit")]
        SetAuthCustHabitRp SetAuthCustHabit(SetAuthCustHabitRt pRt, ActionType type);

        #endregion

        #region 客人/授權人之間的關係記錄

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAuthCustRelationship")]
        SetAuthCustRelationshipRp SetAuthCustRelationship(SetAuthCustRelationshipRt pRt, ActionType type);
        #endregion

        #region 約會管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetContactTranLst")]
        GetContactTranLstRp GetContactTranLst(GetContactTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        SetContactTranRp SetContactTran(SetContactTranRt pRt);

        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetContactTran")]
        GetContactTranRp GetContactTran(GetContactTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetContactTranUsr")]
        GetContactTranUsrRp GetContactTranUsr(GetContactTranUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ GetContactTranParticipant")]
        GetContactTranParticipantRp GetContactTranParticipant(GetContactTranParticipantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ GetContactTranParticipantLst")]
        GetContactTranParticipantLstRp GetContactTranParticipantLst(GetContactTranParticipantLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetContactTranUsrLst")]
        GetContactTranUsrLstRp GetContactTranUsrLst(GetContactTranUsrLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ SetContactTranParticipant")]
        SetContactTranParticipantRp SetContactTranParticipant(SetContactTranParticipantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetContactTranUsr")]
        SetContactTranUsrRp SetContactTranUsr(SetContactTranUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefTable")]
        GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdviceRefNoLst")]
        GetAdviceRefNoLstRp GetAdviceRefNoLst();

        #region 節目管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventLst")]
        GetCorpEventLstRp GetCorpEventLst(GetCorpEventLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventAgentLst")]
        GetCorpEventAgentLstRp GetCorpEventAgentLst(GetCorpEventAgentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventGuestLst")]
        GetCorpEventGuestLstRp GetCorpEventGuestLst(GetCorpEventGuestLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventLst")]
        GetCorpEventRp GetCorpEvent(GetCorpEventRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCorpEvent")]
        SetCorpEventRp SetCorpEvent(SetCorpEventRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventAgentLst")]
        GetCorpEventAgentRp GetCorpEventAgent(GetCorpEventAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventGuestLst")]
        GetCorpEventGuestRp GetCorpEventGuest(GetCorpEventGuestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCorpEventAgent")]
        SetCorpEventAgentRp SetCorpEventAgent(SetCorpEventAgentRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCorpEventGuest")]
        SetCorpEventGuestRp SetCorpEventGuest(SetCorpEventGuestRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLstByAngentCodeLst")]
        GetAgentLstByAngentCodeLstRp GetAgentLstByAngentCodeLst(GetAgentLstByAngentCodeLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCorpEventImport")]
        SetCorpEventImportRp SetCorpEventImport(SetCorpEventImportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCorpEventReport")]
        GetCorpEventReportRp GetCorpEventReport(GetCorpEventReportRt pRt);
        #endregion

        #region "送禮/特批"
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGift")]
        GetGiftRp GetGift(GetGiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftLst")]
        GetGiftLstRp GetGiftLst(GetGiftLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingRefNoForMarketing")]
        GetRoomBookingRefNoForMarketingRp GetRoomBookingRefNoForMarketing(GetRoomBookingRefNoForMarketingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGift")]
        SetGiftRp SetGift(SetGiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptGift")]
        GetRptGiftRp GetRptGift(GetRptGiftRt pRt);
        #endregion

        #region 喜好選項管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPreferenceOptions")]
        GetPreferenceOptionsRp GetPreferenceOptions(GetPreferenceOptionsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPreferenceOptionsLst")]
        GetPreferenceOptionsLstRp GetPreferenceOptionsLst(GetPreferenceOptionsLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPreferenceOptions")]
        SetPreferenceOptionsRp SetPreferenceOptions(SetPreferenceOptionsRt pRt);
        #endregion

        #region 客戶喜好調查表
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPreferenceByRefTable")]
        GetAgentPreferenceByRefTableRp GetAgentPreferenceByRefTable(GetAgentPreferenceByRefTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPreference")]
        GetAgentPreferenceRp GetAgentPreference(GetAgentPreferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentPreference")]
        SetAgentPreferenceRp SetAgentPreference(SetAgentPreferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPersonByAgentCodeIn")]
        GetAgentPersonByAgentCodeInLstRp GetAgentPersonByAgentCodeInLst(GetAgentPersonByAgentCodeInLstRt pRt);
        #endregion

        #region 推廣訊息
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPromotionSMSAgentLstResult")]
        GetPromotionSMSAgentLstRp GetPromotionSMSAgentLst(GetPromotionSMSAgentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPromotionSMSAgentByAgentCodeLst")]
        GetPromotionSMSAgentByAgentCodeLstRp GetPromotionSMSAgentByAgentCodeLst(GetPromotionSMSAgentByAgentCodeLstRt pRt);
        #endregion

        #region Document
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRMSetDocument")]
        SetDocumentRp CRMSetDocument(SetDocumentRt pRt); //ReverseProxy

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMDocumentByRowID")]
        GetDocumentByRowIDRp GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt);
        #endregion

        #region 工作日誌
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetLst_Base")]
        GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt);
        #endregion

        #region User Master
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsers_ByDept")]
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion

        #region 活動代碼
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventCodeList")]
        GetEventCodeListRp GetEventCodeList(GetEventCodeListRt pRt);
        #endregion
    }
}
