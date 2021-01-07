using Newtonsoft.Json;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models {
    #region Request Models 
    public class GetAgentFollowListRt {
        [JsonProperty(PropertyName = "userId")]
        public string pUserID { get; set; }

    }

    public class CheckAccessRightByUserRt {
        [JsonProperty(PropertyName = "userId")]
        public string pUserID { get; set; }

        [JsonProperty(PropertyName = "checkList")]
        public List<AccessRightByUserRtDataModel> pCheckAgentList { get; set; }

    }

    public class GetAgentMDInfoRt {
        [JsonProperty(PropertyName = "agentList")]
        public List<GetAgentMDInfoRtDataModel> pAgentList { get; set; }

        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime pStartDatetime { get; set; }

        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime pEndDatetime { get; set; }

    }

    public class SetTripRt {
        [JsonProperty(PropertyName = "tripRowid")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime wStartDateTime { get; set; }
        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime wEndDateTime { get; set; }
        [JsonProperty(PropertyName = "title")]
        public string wTripTitle { get; set; }
        [JsonProperty(PropertyName = "type")]
        public string wTripType { get; set; }
        [JsonProperty(PropertyName = "location")]
        public string wLocationGrp { get; set; }
        //[JsonProperty(PropertyName = "requestUserId")]
        //public string wUsrId { get; set; }
        [JsonProperty(PropertyName = "requestUserRid")] // OP#15450
        public long wUsrRid { get; set; }
    }

    public class SetTripEventRt {
        [JsonProperty(PropertyName = "eventRowid")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "wholeDay")]
        public string wWholeDay { get; set; }
        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime wStartDateTime { get; set; }
        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime wEndDateTime { get; set; }
        [JsonProperty(PropertyName = "title")]
        public string wActivityTitle { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
        [JsonProperty(PropertyName = "location")]
        public string wActivityLocation { get; set; }
        [JsonProperty(PropertyName = "reminder")]
        public string wReminder { get; set; }
        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime? wReminderDt { get; set; }
        [JsonProperty(PropertyName = "tripRowid")]
        public long wTripRid { get; set; }
        //[JsonProperty(PropertyName = "requestUserId")]
        //public string wUsrId { get; set; }
        [JsonProperty(PropertyName = "requestUserRid")] //OP#15713
        public long wUsrRid { get; set; }
        [JsonProperty(PropertyName = "category")]
        public string wExpCategory { get; set; }
        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }
        [JsonProperty(PropertyName = "regionCD")]
        public string wRegionCD { get; set; }
    }

    public class EditActivityRt {
        [JsonProperty(PropertyName = "activityRowid")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "reminder")]
        public string wReminder { get; set; }
        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime? wReminderDt { get; set; }
        [JsonProperty(PropertyName = "tripRowid")]
        public long wTripRid { get; set; }
        // [JsonProperty(PropertyName = "requestUserId")]
        // public string wUsrId { get; set; }
        [JsonProperty(PropertyName = "requestUserRid")] //OP#15713
        public long wUsrRid { get; set; }

    }

    public class GetRptRollingSumRt {
        [JsonProperty(PropertyName = "startDate")]
        public DateTime? pStartDate { get; set; }
        [JsonProperty(PropertyName = "endDate")]
        public DateTime? pEndDate { get; set; }
    }

    public class GetCurActiveRollTranRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }
    public class GetCurActiveRollTranV2Rt {
        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "byCompNo")]
        public GetCurActiveRollTranRt_byCompNo pByCompNo { get; set; }

        [JsonProperty(PropertyName = "byRollTranNo")]
        public GetCurActiveRollTranRt_byRollTranNo pByRollTranNo { get; set; }

        [JsonProperty(PropertyName = "byAgentCodeIn")]
        public GetCurActiveRollTranRt_byAgentCodeIn pByAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "byIPGPS")]
        public GetCurActiveRollTranRt_byIPGPS pByIPGPS { get; set; }

    }

    public class GetMDContactNotesByRollTranNoRt {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string pRollTranNo { get; set; }
    }

    public class GetCurActiveRollTranRt_byCompNo {
        [JsonProperty(PropertyName = "compNo")]
        public int? pCompNo { get; set; }

    }

    public class GetCurActiveRollTranRt_byRollTranNo {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string pRollTranNo { get; set; }

    }

    public class GetCurActiveRollTranRt_byAgentCodeIn {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

    }

    public class GetCurActiveRollTranRt_byIPGPS {


        [JsonProperty(PropertyName = "ipAddress")]
        public string pIpAddress { get; set; }

        [JsonProperty(PropertyName = "latitude")]
        public decimal? pLatitude { get; set; }
        [JsonProperty(PropertyName = "longitude")]
        public decimal? pLongitude { get; set; }

    }

    public class GetMDContactNotesByRowIDRt {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string pRollTranNo { get; set; }

        [JsonProperty(PropertyName = "rowId")]
        public long? pRowID { get; set; }
    }

    public class SetProcessMDContactNotesRt {

        [JsonProperty(PropertyName = "mdContactNote")]
        public SetMDContactNotesDataModel wHeader { get; set; }

        [JsonProperty(PropertyName = "mdContactNoteDtl")]
        public List<MDContactNoteDtlDataModel> wDtl { get; set; }
    }

    public class SetProcessMDContactNotesV2Rt {

        [JsonProperty(PropertyName = "mdContactNote")]
        public SetMDContactNotesDataV2Model wHeader { get; set; }

        [JsonProperty(PropertyName = "mdContactNoteDtl")]
        public List<MDContactNoteDtlDataModel> wDtl { get; set; }
    }

    public class GetAgentActivityByDateRt {
        [JsonProperty(PropertyName = "agentList")]
        public List<AgentModel> pAgentList { get; set; }

        [JsonProperty(PropertyName = "fmDate")]
        public DateTime? pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime? pToDate { get; set; }

        [JsonProperty(PropertyName = "Date")]
        public DateTime? pDate { get; set; }
    }

    public class GetAgentContactByRowIDRt {
        [JsonProperty(PropertyName = "rowid")]
        public long pRowID { get; set; }
    }

    public class GetAgentDatingByRowIDRt {
        [JsonProperty(PropertyName = "rowid")]
        public long pRowID { get; set; }
    }

    public class SetAgentContactRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "contactMethod")]
        public string wContactMethod { get; set; }

        [JsonProperty(PropertyName = "contactCategory")]
        public string wContactCategory { get; set; }

        [JsonProperty(PropertyName = "contactPersonRid")]
        public long wContactPersonRid { get; set; }

        [JsonProperty(PropertyName = "contactNumber")]
        public string wContactNumber { get; set; }

        [JsonProperty(PropertyName = "contactLocation")]
        public string wContactLocation { get; set; }

        [JsonProperty(PropertyName = "contactDateTime")]
        public DateTime? wContactDateTime { get; set; }

        [JsonProperty(PropertyName = "contactContent")]
        public string wContactContent { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "expenseAmt")]
        public decimal wExpenseAmt { get; set; }

        [JsonProperty(PropertyName = "teamShare")]
        public string wTeamShare { get; set; }

        [JsonProperty(PropertyName = "deptShare")]
        public string wDeptShare { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }
    }

    public class SetAgentDatingRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "title")]

        public string wContactTypeName { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "category")]
        public List<SetAgentDatingCategoryCd> wCategory { get; set; }

        [JsonProperty(PropertyName = "categoryCd")]
        public string wCategoryCd { get; set; }

        [JsonProperty(PropertyName = "subCategory")]
        public List<SetAgentDatingSubCategoryCd> wSubCategory { get; set; }

        [JsonProperty(PropertyName = "subCategoryCd")]
        public string wSubCategoryCd { get; set; }

        [JsonProperty(PropertyName = "deptCd")]
        public string wDeptCd { get; set; }

        [JsonProperty(PropertyName = "expAmount")]
        public decimal wExpAmount { get; set; }

        [JsonProperty(PropertyName = "expAmountCurrCode")]
        public string wExpAmountCurrCode { get; set; }

        [JsonProperty(PropertyName = "dateFrom")]
        public DateTime? wDateFrom { get; set; }

        [JsonProperty(PropertyName = "dateTo")]
        public DateTime? wDateTo { get; set; }

        [JsonProperty(PropertyName = "contactStatus")]
        public string wContactStatus { get; set; }

        [JsonProperty(PropertyName = "contactStatusCName")]
        public string wContactStatusName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "crtDt")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "reason")]
        public string wReason { get; set; }

        [JsonProperty(PropertyName = "purpose")]
        public string wPurpose { get; set; }

        [JsonProperty(PropertyName = "adviceRid")]
        public long wAdviceRid { get; set; }

        [JsonProperty(PropertyName = "period")]
        public string wPeriod { get; set; }

        [JsonProperty(PropertyName = "approver")]
        public long wApprover { get; set; }

        [JsonProperty(PropertyName = "region")]
        public string wRegion { get; set; }

        [JsonProperty(PropertyName = "assistantDt")]
        public DateTime? wAssistantDt { get; set; }

        [JsonProperty(PropertyName = "approverDt")]
        public DateTime? wApproverDt { get; set; }
    }

    public class SetAgentDatingCategoryCd {

        [JsonProperty(PropertyName = "categoryCd")]
        public string wCategoryCd { get; set; }
    }

    public class SetAgentDatingSubCategoryCd {

        [JsonProperty(PropertyName = "subCategoryCd")]
        public string wSubCategoryCd { get; set; }
    }

    public class SetAgentDatingParticipantRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "participated")]
        public char wParticipated { get; set; }
    }

    public class SetAgentDatingUsrRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }

        [JsonProperty(PropertyName = "usrRid")]
        public long wUsrRid { get; set; }
    }

    public class SetAgentDatingTaskSheetRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "counterRid")]
        public long wCounterRid { get; set; }

        [JsonProperty(PropertyName = "usrRid")]
        public long wUsrRid { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? wDate { get; set; }

        [JsonProperty(PropertyName = "tasktype")]
        public string wTaskType { get; set; }

        [JsonProperty(PropertyName = "subtasktype")]
        public string wSubTaskType { get; set; }

        [JsonProperty(PropertyName = "isInhouse")]
        public char wIsInhouse { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string wContent { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "relateAgentCodeIn")]
        public string wRelateAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "datingRid")]
        public long wRelatedRid { get; set; }

        [JsonProperty(PropertyName = "hasDoc")]
        public char wHasDoc { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }

        [JsonProperty(PropertyName = "taskSheetStatus")]
        public string wTaskSheetStatus { get; set; }

        [JsonProperty(PropertyName = "followupBy")]
        public long wFollowUpBy { get; set; }

        [JsonProperty(PropertyName = "taskSheetUsrLst")]
        public List<SetAgentDatingTaskSheetUsrRt> wTaskSheetUsrLst { get; set; }

        public XElement wTaskSheetUsrLstXML { get; set; }
    }

    public class SetAgentDatingTaskSheetUsrRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }

        [JsonProperty(PropertyName = "usrRid")]
        public long wUsrRid { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
    }

    public class SetCustomEventRt {
        [JsonProperty(PropertyName = "activityRowid")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "wholeDay")]
        public string wWholeDay { get; set; }
        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime wStartDateTime { get; set; }
        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime wEndDateTime { get; set; }
        [JsonProperty(PropertyName = "title")]
        public string wActivityTitle { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
        [JsonProperty(PropertyName = "location")]
        public string wActivityLocation { get; set; }
        [JsonProperty(PropertyName = "reminder")]
        public string wReminder { get; set; }
        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime? wReminderDt { get; set; }
        [JsonProperty(PropertyName = "tripRowid")]
        public long wTripRid { get; set; }
        //[JsonProperty(PropertyName = "requestUserId")]
        //public string wUsrId { get; set; }
        [JsonProperty(PropertyName = "requestUserRid")] // OP#15450
        public long wUsrRid { get; set; }
        [JsonProperty(PropertyName = "category")]
        public string wExpCategory { get; set; }
        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }
        [JsonProperty(PropertyName = "regionCD")]
        public string wRegionCD { get; set; }
    }

    public class SetAgentDatingProcessRt {
        [JsonProperty(PropertyName = "datingHeader")]
        public SetAgentDatingRt wDatingHeader { get; set; }
        [JsonProperty(PropertyName = "datingUsrLst")]
        public List<SetAgentDatingUsrRt> wDatingUsrLst { get; set; }
        [JsonProperty(PropertyName = "datingParticipantLst")]
        public List<SetAgentDatingParticipantRt> wDatingParticipantLst { get; set; }
        [JsonProperty(PropertyName = "datingTaskSheetLst")]
        public List<SetAgentDatingTaskSheetRt> wDatingTaskSheetLst { get; set; }

    }
    public class GetHasActivityAgentCountByDateRt {
        [JsonProperty(PropertyName = "agentList")]
        public List<AgentCodeInModel> wAgentCodeInLst { get; set; }
        [JsonProperty(PropertyName = "fmDate")]
        public DateTime wFmDate { get; set; }
        [JsonProperty(PropertyName = "toDate")]
        public DateTime wToDate { get; set; }
    }

    public class GetManagementMonitorListRt {
        [JsonProperty(PropertyName = "adAccount")]
        public string pUsrId { get; set; }
    }

    public class SetAppointDinnerRt {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "theme")]
        public string wTheme { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
        [JsonProperty(PropertyName = "updUsrId")]
        public long wUpdBy { get; set; }
    }

    public class GetAppointDinnerRt {
        [JsonProperty(PropertyName = "refID")]
        public long RowID { get; set; }
    }

    public class GetAgentMDWinLossV3Rt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "includeSubAgentFlag")]
        public string wIncludeSubAgentFlag { get; set; }

        [JsonProperty(PropertyName = "profileFlag")]
        public string wProfileFlag { get; set; }

        [JsonProperty(PropertyName = "provideServiceFlag")]
        public string wProvideServiceFlag { get; set; }

        [JsonProperty(PropertyName = "creditFlag")]
        public string wCreditFlag { get; set; }

        [JsonProperty(PropertyName = "assetsFlag")]
        public string wAssetsFlag { get; set; }

        [JsonProperty(PropertyName = "performanceFlag")]
        public string wPerformanceFlag { get; set; }

        [JsonProperty(PropertyName = "usrId")]
        public long wUsrID { get; set; }

    }

    public class GetAgentMDWinLossV4Rt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "includeSubAgentFlag")]
        public string wIncludeSubAgentFlag { get; set; }

        [JsonProperty(PropertyName = "profileFlag")]
        public string wProfileFlag { get; set; }

        [JsonProperty(PropertyName = "requestFlag")]
        public string wRequestFlag { get; set; }

        [JsonProperty(PropertyName = "performanceFlag")]
        public string wPerformanceFlag { get; set; }

        [JsonProperty(PropertyName = "checkInFlag")]
        public string wCheckInFlag { get; set; }

        [JsonProperty(PropertyName = "creditFlag")]
        public string wCreditFlag { get; set; }

        [JsonProperty(PropertyName = "assetsFlag")]
        public string wAssetsFlag { get; set; }

        [JsonProperty(PropertyName = "expensesFlag")]
        public string wExpensesFlag { get; set; }

        [JsonProperty(PropertyName = "provideServiceFlag")]
        public string wProvideServiceFlag { get; set; }

        [JsonProperty(PropertyName = "preferenceFlag")]
        public string wPreferenceFlag { get; set; }


        [JsonProperty(PropertyName = "usrId")]
        public long wUsrID { get; set; }

    }

    public class GetAgentMDWinLossV5Rt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "includeSubAgentFlag")]
        public string wIncludeSubAgentFlag { get; set; }

        [JsonProperty(PropertyName = "profileFlag")]
        public string wProfileFlag { get; set; }

        [JsonProperty(PropertyName = "requestFlag")]
        public string wRequestFlag { get; set; }

        [JsonProperty(PropertyName = "pLoyaltyRatingFlag")]
        public string wpLoyaltyRatingFlag { get; set; }


        [JsonProperty(PropertyName = "performanceFlag")]
        public string wPerformanceFlag { get; set; }

        [JsonProperty(PropertyName = "checkInFlag")]
        public string wCheckInFlag { get; set; }

        [JsonProperty(PropertyName = "creditFlag")]
        public string wCreditFlag { get; set; }

        [JsonProperty(PropertyName = "assetsFlag")]
        public string wAssetsFlag { get; set; }

        [JsonProperty(PropertyName = "expensesFlag")]
        public string wExpensesFlag { get; set; }

        [JsonProperty(PropertyName = "provideServiceFlag")]
        public string wProvideServiceFlag { get; set; }

        [JsonProperty(PropertyName = "preferenceFlag")]
        public string wPreferenceFlag { get; set; }


        [JsonProperty(PropertyName = "usrId")]
        public long wUsrID { get; set; }

    }

    public class GetComplaintRequestListRt {
        [JsonProperty("adAccount")]
        public string pADAccount { get; set; }
    }

    public class GetAssistantMonitorSummaryRt {
        [JsonProperty("adAccount")]
        public string pADAccount { get; set; }

        [JsonProperty("requestFigure")]
        public RequestFigureModel[] pRequestFigureLst { get; set; }
    }

    public class GetMDAgentTypeApproveListRt {
        [JsonProperty("recStatus")]
        public string pRecStatus { get; set; }
    }

    public class SetMDAgentTypeApproveAgentTypeRt {
        [JsonProperty("requestRID")]
        public long pRequestRID { get; set; }

        [JsonProperty("agentType")]
        public string pAgentType { get; set; }

        [JsonProperty("agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty("updBy")]
        public long pUpdBy { get; set; }
    }

    public class GetMDAgentTeamListRt {
        [JsonProperty("teamName")]
        public string pTeamName { get; set; }
    }
    #endregion

    #region Response Models
    public class GetAgentFollowListRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<AgentFollowListDataModel> wLst { get; set; }
    }

    public class CheckAccessRightByUserRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public AccessRightByUserRpDataModel wResult { get; set; }
    }

    public class GetAgentMDInfoRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public GetAgentMDInfoDataModel wAgentMDInfoData { get; set; }
    }

    public class SetTripRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetTripResultModel result { get; set; }
    }

    public class SetTripEventRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetTripEventResultModel result { get; set; }
    }

    public class EditActivityRp : SUNMDApiResponseBase {

    }

    public class GetRptRollingSumRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<RptRollingSumModel> wLst { get; set; }
    }

    public class GetCurActiveRollTranRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<GetCurActiveRollTranDataModel> wLst { get; set; }
    }



    public class GetMDContactNoteOptionListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "Followby")]
        public List<MDContactNoteOptionModel> wFlst { get; set; }

        [JsonProperty(PropertyName = "OnSiteby")]
        public List<MDContactNoteOptionModel> wOlst { get; set; }
    }

    public class GetMDContactNotesByRowIDRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public MDContactNoteDataModel result { get; set; }
    }

    public class GetMDContactNoteOptionListV2Rp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<MDContactNoteOptionModel> wFlst { get; set; }


    }


    public class SetProcessMDContactNotesRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetTripEventResultModel result { get; set; }
    }

    public class SetProcessMDContactNotesV2Rp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetTripEventResultModel result { get; set; }
    }

    public class GetAgentActivityByDateRp {
        [JsonProperty(PropertyName = "agentList")]
        public List<GetAgentActivityByDateDataModel> wAgentActivityByDateLst { get; set; }
    }

    public class GetAgentContactByRowIDRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public AgentContactModel wResult { get; set; }
    }

    public class GetAgentDatingByRowIDRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public AgentDatingModel wResult { get; set; }
    }

    public class SetAgentContactRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentContactResultModel wResult { get; set; }
    }

    public class SetAgentDatingRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentDatingResultModel wResult { get; set; }
    }

    public class SetCustomEventRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetCustomEventResultModel result { get; set; }
    }

    public class SetAgentDatingUsrRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentDatingUsrResultModel wResult { get; set; }
    }

    public class SetAgentDatingParticipantRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentDatingParticipantResultModel wResult { get; set; }
    }

    public class SetAgentDatingTaskSheetRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentDatingTaskSheetResultModel wResult { get; set; }
    }

    public class SetAgentDatingTaskSheetUsrRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentDatingTaskSheetUsrResultModel wResult { get; set; }
    }

    public class GetAgentContactDatingOptionListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "contact")]
        public List<AgentContactDatingOptionModel> wClst { get; set; }

        [JsonProperty(PropertyName = "dating")]
        public List<AgentContactDatingOptionModel> wDlst { get; set; }
    }

    public class SetAgentDatingProcessRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetAgentDatingProcessResultModel wResult { get; set; }
    }

    public class GetHasActivityAgentCountByDateRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<HasActivityAgentCountByDateModel> wResult { get; set; }

    }

    public class GetManagementMonitorListRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<GetManagementMonitorListResultModel> wResult { get; set; }
    }

    public class GetManagementMonitorListV2Rp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<GetManagementMonitorListV2ResultModel> wResult { get; set; }
    }

    public class GetManagementCategoryRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<GetManagementCategoryResultModel> wResult { get; set; }
    }

    public class GetTeamListRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public List<GetTeamListResultModel> wResult { get; set; }
    }

    public class SetAppointDinnerRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public SetAppointDinnerResultModel wResult { get; set; }
    }

    public class GetAppointDinnerRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public GetAppointDinnerResultModel wResult { get; set; }
    }

    public class GetAgentMDWinLossV3Rp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public string wResult { get; set; }
    }
    public class GetAgentMDWinLossV4Rp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public string wResult { get; set; }
    }
    public class GetAgentMDWinLossV5Rp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public string wResult { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class GetComplaintRequestListRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        [XmlArray("ResultLst"), XmlArrayItem("Result")]
        public GetComplaintRequestListModel[] wResult { get; set; }
    }

    public class GetAssistantMonitorSummaryRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public GetAssistantMonitorSummaryModel[] wResult { get; set; }
    }

    public class GetMDAgentTypeApproveListRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public List<GetMDAgentTypeApproveListModel> wLst { get; set; }
    }

    public class SetMDAgentTypeApproveAgentTypeRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetMDAgentTypeApproveAgentTypeModel wResult { get; set; }
    }

    public class GetMDAgentTeamListRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public List<GetMDAgentTeamListModel> wLst { get; set; }
    }
    #endregion

    #region Data Models
    public class SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }

    public class AgentFollowListDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }
    }

    public class AccessRightByUserRtDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
    }

    public class AccessRightByUserRpDataModel {
        [JsonProperty(PropertyName = "accessList")]
        public List<AccessRightByUserRtDataModel> wAccessList { get; set; }

        [JsonProperty(PropertyName = "denyList")]
        public List<AccessRightByUserRtDataModel> wdenyList { get; set; }
    }

    public class GetAgentMDInfoRtDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
    }

    public class GetAgentMDInfoDataModel {
        [JsonProperty(PropertyName = "activityList")]
        public List<ActivityDataModel> wActivityList { get; set; }

        [JsonProperty(PropertyName = "tripList")]
        public List<TripDataModel> wTripList { get; set; }

        [JsonProperty(PropertyName = "eventList")]
        public List<EventDataModel> wEventList { get; set; }
    }

    public class ActivityDataModel {
        [JsonProperty(PropertyName = "rowid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "wholeDay")]
        public char wWholeDay { get; set; }

        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime? wStartDateTime { get; set; }

        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime? wEndDateTime { get; set; }

        [JsonProperty(PropertyName = "reminder")]
        public char wReminder { get; set; }

        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime? wReminderDt { get; set; }

        [JsonProperty(PropertyName = "tripRowid")]
        public long wTripRid { get; set; }

        [JsonProperty(PropertyName = "category")]
        public string wExpCategory { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }
    }

    public class TripDataModel {
        [JsonProperty(PropertyName = "rowid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime? wStartDateTime { get; set; }

        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime? wEndDateTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wTripTitle { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wTripType { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "createdBy")]
        public string wCreateByCName { get; set; }
    }

    public class EventDataModel {
        [JsonProperty(PropertyName = "rowid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wholeDay")]
        public char wWholeDay { get; set; }

        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime? wStartDateTime { get; set; }

        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime? wEndDateTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wActivityTitle { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wActivityLocation { get; set; }

        [JsonProperty(PropertyName = "reminder")]
        public char wReminder { get; set; }

        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime? wReminderDt { get; set; }

        [JsonProperty(PropertyName = "tripRowid")]
        public long wTripRid { get; set; }

        [JsonProperty(PropertyName = "category")]
        public string wExpCategory { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }
    }

    public class SetTripResultModel {
        [JsonProperty(PropertyName = "tripRowid")]
        public long RowID { get; set; }
    }

    public class SetTripEventResultModel {
        [JsonProperty(PropertyName = "eventRowid")]
        public long RowID { get; set; }
    }

    public class SetCustomEventResultModel {
        [JsonProperty(PropertyName = "activityRowid")]
        public long? wActivityRowID { get; set; }
    }

    public class RptRollingSumModel {
        [JsonProperty(PropertyName = "wAgentType")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "wCompNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "wDate")]
        public DateTime wDate { get; set; }

        [JsonProperty(PropertyName = "wAgentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "wBetType")]
        public string wPlayType { get; set; }

        [JsonProperty(PropertyName = "wType")]
        public string wShowType { get; set; }

        [JsonProperty(PropertyName = "wCashRollingHKD")]
        public decimal wCashRollingHKD { get; set; }

        [JsonProperty(PropertyName = "wTotalRollingHKD")]
        public decimal wTotalRollingHKD { get; set; }

        [JsonProperty(PropertyName = "wCreditRollingHKD")]
        public decimal wCreditRollingHKD { get; set; }

        [JsonProperty(PropertyName = "wWinLossHKD")]
        public decimal wWinLossHKD { get; set; }
    }

    public class GetCurActiveRollTranDataModel {

        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wRollTranNo")]
        public string wTranNo { get; set; }

        [JsonProperty(PropertyName = "wInDateTime")]
        public DateTime wInDateTime { get; set; }

        [JsonProperty(PropertyName = "wOutDateTime")]
        public DateTime? wOutDateTime { get; set; }

        [JsonProperty(PropertyName = "wCompNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "wCompCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "wRollingKey")]
        public decimal wRollingKey { get; set; }

        [JsonProperty(PropertyName = "wTotalRolling")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "wWinLoss")]
        public decimal wWinLoss { get; set; }
    }

    public class MDContactNoteOptionModel {

        [JsonProperty(PropertyName = "RowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "wType")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "wCode")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "wTitle")]
        public string wTitle { get; set; }
    }

    public class MDContactNoteDataModel {

        [JsonProperty(PropertyName = "RowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wRollTranNo")]
        public string wRollTranNo { get; set; }

        [JsonProperty(PropertyName = "wInDateTime")]
        public DateTime wInDateTime { get; set; }

        [JsonProperty(PropertyName = "wOutDateTime")]
        public DateTime? wOutDateTime { get; set; }

        [JsonProperty(PropertyName = "wCompNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "wCompCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "wRollingKey")]
        public decimal wRollingKey { get; set; }

        [JsonProperty(PropertyName = "wTotalRolling")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "wWinLoss")]
        public decimal wWinLoss { get; set; }


        [JsonProperty(PropertyName = "wAgentType")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "wContactRemark")]
        public string wContactRemark { get; set; }

        [JsonProperty(PropertyName = "wOnSiteContactBy")]
        public long wOnSiteContactBy { get; set; }

        [JsonProperty(PropertyName = "wOnSiteContactByCName")]
        public string wOnSiteContactByCName { get; set; }

        [JsonProperty(PropertyName = "wFollowBy")]
        public long wFollowBy { get; set; }

        [JsonProperty(PropertyName = "wFollowByCName")]
        public string wFollowByCName { get; set; }

        [JsonProperty(PropertyName = "wUpdBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "wUpdByCName")]
        public string wUpdByCName { get; set; }

        [JsonProperty(PropertyName = "wUpdDt")]
        public DateTime wUpdDt { get; set; }

        [JsonProperty(PropertyName = "wOnSiteRemark")]
        public string wOnSiteRemark { get; set; }

        [JsonProperty(PropertyName = "wMDContactNoteDtl")]
        public List<MDContactNoteDtlDataModel> wMDContactNoteDtl { get; set; }
    }

    public class MDContactNoteDtlDataModel {
        [JsonProperty(PropertyName = "RowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "mdContactNotesRid")]
        public long wMDContactNotesRid { get; set; }

        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }

        [JsonProperty(PropertyName = "option")]
        public string wOption { get; set; }

        [JsonProperty(PropertyName = "value")]
        public string wValue { get; set; }
    }

    public class SetProcessMDContactNotesResultModel {
        [JsonProperty(PropertyName = "MDContactNotesRowid")]
        public long RowID { get; set; }
    }

    public class SetMDContactNotesDataModel {
        [JsonProperty(PropertyName = "RowID")]
        public long? RowID { get; set; }
        //[JsonProperty(PropertyName = "wAgentType")]
        //public string wAgentType { get; set; }
        [JsonProperty(PropertyName = "wRollTranNo")]
        public string wTranNo { get; set; }
        [JsonProperty(PropertyName = "wContactRemark")]
        public string wContactRemark { get; set; }
        [JsonProperty(PropertyName = "wOnSiteRemark")]
        public string wOnSiteRemark { get; set; }
        //[JsonProperty(PropertyName = "wFieldIdentity")]
        //public string wFieldIdentity { get; set; }
        [JsonProperty(PropertyName = "wOnSiteContactBy")]
        public long? wOnSiteContactBy { get; set; }
        [JsonProperty(PropertyName = "wFollowBy")]
        public long? wMDFollowBy { get; set; }
        [JsonProperty(PropertyName = "wUpdBy")]
        public long wMDUpdBy { get; set; }

        [JsonProperty(PropertyName = "wPublicIP")]
        public string wPublicIP { get; set; }
        [JsonProperty(PropertyName = "wOnsitePublicIP")]
        public string wOnsitePublicIP { get; set; }

    }

    public class SetMDContactNotesDataV2Model {
        [JsonProperty(PropertyName = "RowID")]
        public long? RowID { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public string wTranNo { get; set; }
        [JsonProperty(PropertyName = "contactRemark")]
        public string wContactRemark { get; set; }
        [JsonProperty(PropertyName = "onSiteRemark")]
        public string wOnSiteRemark { get; set; }

        [JsonProperty(PropertyName = "onSiteContactBy")]
        public long? wOnSiteContactBy { get; set; }
        [JsonProperty(PropertyName = "followBy")]
        public long? wMDFollowBy { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public long wMDUpdBy { get; set; }

        [JsonProperty(PropertyName = "PublicIP")]
        public string wPublicIP { get; set; }
        [JsonProperty(PropertyName = "onsitePublicIP")]
        public string wOnsitePublicIP { get; set; }

        [JsonProperty(PropertyName = "followLatitude")]
        public string wFollowLatitude { get; set; }
        [JsonProperty(PropertyName = "onSiteLatitude")]
        public string wOnSiteLatitude { get; set; }

        [JsonProperty(PropertyName = "followLongitude")]
        public string wFollowLongitude { get; set; }
        [JsonProperty(PropertyName = "onSiteLongitude")]
        public string wOnSiteLongitude { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string wAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "authNickname")]
        public string wAuthNickname { get; set; }

        [JsonProperty(PropertyName = "thisTimeIdentity")]
        public string wMDAgentType { get; set; }

    }


    public class AgentModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
    }

    public class TripRidModel {
        public long? wTripRid { get; set; }
    }

    public class GetAgentActivityByDateDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentMDBossCName")]
        public string wAgentMDBossCName { get; set; }

        [JsonProperty(PropertyName = "isOnfloor")]
        public string wIsOnfloor { get; set; }

        [JsonProperty(PropertyName = "tripList")]
        public List<TripModel> wTripList { get; set; }

        [JsonProperty(PropertyName = "taskList")]
        public List<ActivityModel> wActivityLst { get; set; }
    }

    public class TripModel {
        [JsonProperty(PropertyName = "rowid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime? wStartDatetime { get; set; }

        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime? wEndDatetime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wTripTitle { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wTripType { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "createdBy")]
        public string wCreateByCName { get; set; }

    }

    public class ActivityModel {
        [JsonProperty(PropertyName = "activityRowId")]
        public long? wActivityRowId { get; set; }

        [JsonProperty(PropertyName = "isFullControlBySunpeople")]
        public string wIsFullControlBySunpeople { get; set; }

        [JsonProperty(PropertyName = "reminder")]
        public string wReminder { get; set; }

        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime? wReminderDt { get; set; }

        [JsonProperty(PropertyName = "categoryType")]
        public string wCategoryType { get; set; }

        [JsonProperty(PropertyName = "categoryDetailType")]
        public string wCategoryDetailType { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? wDate { get; set; }

        [JsonProperty(PropertyName = "startDatetime")]
        public DateTime? wStartDatetime { get; set; }

        [JsonProperty(PropertyName = "endDatetime")]
        public DateTime? wEndDatetime { get; set; }

        [JsonProperty(PropertyName = "wholeDay")]
        public string wWholeDay { get; set; }

        [JsonProperty(PropertyName = "regionList")]
        public List<RegionModel> wRegionList { get; set; }

        [JsonProperty(PropertyName = "categoryName")]
        public string wCategoryName { get; set; }

        [JsonProperty(PropertyName = "locationName")]
        public string wLocationName { get; set; }

        [JsonProperty(PropertyName = "shortRemark")]
        public string wShortRemark { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "tripRowId")]
        public long? wTripRowID { get; set; }

        [JsonProperty(PropertyName = "tripName")]
        public string wTripName { get; set; }
    }

    public class AgentContactModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "curDateTime")]
        public DateTime? wCurDateTime { get; set; }

        [JsonProperty(PropertyName = "deptRid")]
        public long wDeptRid { get; set; }

        [JsonProperty(PropertyName = "departmentCName")]
        public string wDepartmentCName { get; set; }

        [JsonProperty(PropertyName = "departmentEName")]
        public string wDepartmentEName { get; set; }

        [JsonProperty(PropertyName = "teamRid")]
        public long wTeamRid { get; set; }

        [JsonProperty(PropertyName = "teamName")]
        public string wTeamName { get; set; }

        [JsonProperty(PropertyName = "contactMethod")]
        public string wContactMethod { get; set; }

        [JsonProperty(PropertyName = "contactCategory")]
        public string wContactCategory { get; set; }

        [JsonProperty(PropertyName = "contactPersonRid")]
        public long wContactPersonRid { get; set; }

        [JsonProperty(PropertyName = "contactPersonCName")]
        public string wContactPersonCName { get; set; }

        [JsonProperty(PropertyName = "contactNumber")]
        public string wContactNumber { get; set; }

        [JsonProperty(PropertyName = "contactLocation")]
        public string wContactLocation { get; set; }

        [JsonProperty(PropertyName = "contactDateTime")]
        public DateTime? wContactDateTime { get; set; }

        [JsonProperty(PropertyName = "contactContent")]
        public string wContactContent { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "currCodeCName")]
        public string wCurrCName { get; set; }

        [JsonProperty(PropertyName = "expenseAmt")]
        public decimal wExpenseAmt { get; set; }

        [JsonProperty(PropertyName = "teamShare")]
        public string wTeamShare { get; set; }

        [JsonProperty(PropertyName = "deptShare")]
        public string wDeptShare { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updByCName")]
        public string wUpdByCName { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "contactMethodCName")]
        public string wContactMethodCName {
            get {
                if (!string.IsNullOrEmpty(wContactMethod) && AgentContactMethodLst.Options.Any(o => o.Key == wContactMethod)) {
                    return AgentContactMethodLst.Options.Where(o => o.Key == wContactMethod).FirstOrDefault().Title;
                } else return "";
            }
        }

        [JsonProperty(PropertyName = "contactCategoryCName")]
        public string wContactCategoryCName {
            get {
                if (!string.IsNullOrEmpty(wContactCategory) && AgentContactCategoryLst.Options.Any(o => o.Key == wContactCategory)) {
                    return AgentContactCategoryLst.Options.Where(o => o.Key == wContactCategory).FirstOrDefault().Title;
                } else return "";
            }
        }
    }

    public class AgentDatingModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompName { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wContactTypeName { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string wRefNo { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "category")]
        public List<AgentDatingCategoryModel> wCategory { get; set; }

        [JsonProperty(PropertyName = "subCategory")]
        public List<AgentDatingSubCategoryModel> wSubCategory { get; set; }

        [JsonProperty(PropertyName = "deptCd")]
        public string wDeptCd { get; set; }

        [JsonProperty(PropertyName = "deptCName")]
        public string wDeptName { get; set; }

        [JsonProperty(PropertyName = "reason")]
        public string wReason { get; set; }

        [JsonProperty(PropertyName = "purpose")]
        public string wPurpose { get; set; }

        [JsonProperty(PropertyName = "purposeName")]
        public string wPurposeName { get; set; }

        [JsonProperty(PropertyName = "adviceRid")]
        public long wAdviceRid { get; set; }

        [JsonProperty(PropertyName = "adviceName")]
        public string wAdviceName { get; set; }

        [JsonProperty(PropertyName = "period")]
        public string wPeriod { get; set; }

        [JsonProperty(PropertyName = "periodName")]
        public string wPeriodName { get; set; }

        [JsonProperty(PropertyName = "approver")]
        public long wApprover { get; set; }

        [JsonProperty(PropertyName = "approverName")]
        public string wApproverName { get; set; }

        [JsonProperty(PropertyName = "region")]
        public string wRegion { get; set; }

        [JsonProperty(PropertyName = "regionName")]
        public string wRegionName { get; set; }

        [JsonProperty(PropertyName = "assistantDt")]
        public DateTime? wAssistantDt { get; set; }

        [JsonProperty(PropertyName = "approverDt")]
        public DateTime? wApproverDt { get; set; }

        [JsonProperty(PropertyName = "expAmount")]
        public decimal wExpAmount { get; set; }

        [JsonProperty(PropertyName = "expAmountCurrCode")]
        public string wExpAmountCurrCode { get; set; }

        [JsonProperty(PropertyName = "expAmountCurrCodeCName")]
        public string wExpAmountCurrCodeName { get; set; }

        [JsonProperty(PropertyName = "dateFrom")]
        public DateTime? wDateFrom { get; set; }

        [JsonProperty(PropertyName = "dateTo")]
        public DateTime? wDateTo { get; set; }

        [JsonProperty(PropertyName = "contactStatus")]
        public string wContactStatus { get; set; }

        [JsonProperty(PropertyName = "contactStatusCName")]
        public string wContactStatusName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }

        [JsonProperty(PropertyName = "crtBy")]
        public long wCrtBy { get; set; }

        [JsonProperty(PropertyName = "crtByCName")]
        public string wCrtByName { get; set; }

        [JsonProperty(PropertyName = "crtDt")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updByCName")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "statusName")]
        public string wStatusName {
            get {
                if (wStatus != '\0') {
                    return CRMStatusOptionLst.Options.Where(o => o.Key == wStatus.ToString()).FirstOrDefault().Title;
                } else return "";
            }
        }

        [JsonProperty(PropertyName = "participantLst")]
        public List<AgentDatingParticipantModel> wParticipantLst { get; set; }

        [JsonProperty(PropertyName = "usrLst")]
        public List<AgentDatingUsrModel> wUsrLst { get; set; }

        [JsonProperty(PropertyName = "taskSheetLst")]
        public List<AgentDatingTaskSheetModel> wTaskSheetLst { get; set; }
    }

    public class AgentDatingCategoryModel {
        [JsonProperty(PropertyName = "categoryCd")]
        public string wCategoryCd { get; set; }

        [JsonProperty(PropertyName = "categoryName")]
        public string wCategoryName { get; set; }
    }

    public class AgentDatingSubCategoryModel {
        [JsonProperty(PropertyName = "subCategoryCd")]
        public string wSubCategoryCd { get; set; }

        [JsonProperty(PropertyName = "subCategoryName")]
        public string wSubCategoryName { get; set; }
    }

    public class SetAgentDatingResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class SetAgentContactResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class SetAgentDatingProcessResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long? RowID { get; set; }
    }

    public class AgentDatingParticipantModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode_Display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string wAgentName { get; set; }

        [JsonProperty(PropertyName = "participated")]
        public char wParticipated { get; set; }

        [JsonProperty(PropertyName = "crtBy")]
        public long wCrtBy { get; set; }

        [JsonProperty(PropertyName = "crtByCName")]
        public string wCrtByName { get; set; }

        [JsonProperty(PropertyName = "crtDt")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updByName")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }
    }

    public class AgentDatingUsrModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "usrRid")]
        public long wUsrRid { get; set; }

        [JsonProperty(PropertyName = "usrName")]
        public string wUsrName { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string wCompName { get; set; }

        [JsonProperty(PropertyName = "deptCd")]
        public string wDeptCd { get; set; }

        [JsonProperty(PropertyName = "deptName")]
        public string wDeptName { get; set; }

        [JsonProperty(PropertyName = "crtBy")]
        public long wCrtBy { get; set; }

        [JsonProperty(PropertyName = "crtByName")]
        public string wCrtByName { get; set; }

        [JsonProperty(PropertyName = "crtDt")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updByName")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }
    }

    public class AgentDatingTaskSheetModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string wCompName { get; set; }

        [JsonProperty(PropertyName = "counterRid")]
        public long wCounterRid { get; set; }

        [JsonProperty(PropertyName = "serviceCounterName")]
        public string wServiceCounterName { get; set; }

        [JsonProperty(PropertyName = "deptCd")]
        public string wDeptCd { get; set; }

        [JsonProperty(PropertyName = "deptName")]
        public string wDeptName { get; set; }

        [JsonProperty(PropertyName = "usrRid")]
        public long wUsrRid { get; set; }

        [JsonProperty(PropertyName = "usrName")]
        public string wUsrName { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? wDate { get; set; }

        [JsonProperty(PropertyName = "taskType")]
        public string wTaskType { get; set; }

        [JsonProperty(PropertyName = "taskTypeTitle")]
        public string wTaskTypeTitle { get; set; }

        [JsonProperty(PropertyName = "subTaskType")]
        public string wSubTaskType { get; set; }

        [JsonProperty(PropertyName = "subTaskTypeTitle")]
        public string wSubTaskTypeTitle { get; set; }

        [JsonProperty(PropertyName = "isInhouse")]
        public char wIsInhouse { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string wContent { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "relateAgentCodeIn")]
        public string wRelateAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "relateAgentCode_Display")]
        public string wReqAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "relateAgentName")]
        public string wReqAgentName { get; set; }

        [JsonProperty(PropertyName = "crtBy")]
        public long wCrtBy { get; set; }

        [JsonProperty(PropertyName = "crtByName")]
        public string wCrtByName { get; set; }

        [JsonProperty(PropertyName = "crtDt")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updByName")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "taskSheetStatus")]
        public string wTaskSheetStatus { get; set; }

        [JsonProperty(PropertyName = "taskSheetUsrLst")]
        public List<AgentDatingTaskSheetUsrModel> wTaskSheetUsrLst { get; set; }
    }

    public class AgentDatingTaskSheetUsrModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "usrRid")]
        public long wUsrRid { get; set; }

        [JsonProperty(PropertyName = "usrName")]
        public string wUsrName { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char wStatus { get; set; }

        [JsonProperty(PropertyName = "deptCd")]
        public string wDeptCd { get; set; }

        [JsonProperty(PropertyName = "deptName")]
        public string wDeptName { get; set; }

        [JsonProperty(PropertyName = "crtBy")]
        public long wCrtBy { get; set; }

        [JsonProperty(PropertyName = "crtByName")]
        public string wCrtByName { get; set; }

        [JsonProperty(PropertyName = "crtDt")]
        public DateTime? wCrtDt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "updByName")]
        public string wUpdByName { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
    }

    public class SetAgentDatingUsrResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class SetAgentDatingParticipantResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class SetAgentDatingTaskSheetResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class SetAgentDatingTaskSheetUsrResultModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class AgentContactDatingOptionModel {

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "parentCode")]
        public string wParentCode { get; set; }

        [JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "departmentCode")]
        public string wDepartmentCode { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wTitle { get; set; }
    }

    public class HasActivityAgentCountByDateModel {
        [JsonProperty(PropertyName = "date")]

        public string wDate { get; set; }

        [JsonProperty(PropertyName = "hasActivityAgentCount")]

        public int wHasActivityAgentCount { get; set; }

        [JsonProperty(PropertyName = "agentList")]
        public List<AgentCodeInModel> wAgentCodeInList { get; set; }

    }

    public class AgentCodeInModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

    }

    public class GetManagementMonitorListResultModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }
        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }
        [JsonProperty(PropertyName = "nickName")]
        public string wNickName { get; set; }
        [JsonProperty(PropertyName = "mdBossCName")]
        public string wMDBossCName { get; set; }
        [JsonProperty(PropertyName = "mdBossNickName")]
        public string wMDBossNickName { get; set; }
        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }
        [JsonProperty(PropertyName = "subCategory")]
        public string wSubCategory { get; set; }
        [JsonProperty(PropertyName = "categoryName")]
        public string wCategoryName { get; set; }
        [JsonProperty(PropertyName = "subCategoryName")]
        public string wSubCategoryName { get; set; }
        [JsonProperty(PropertyName = "hasContact")]
        public string wHasContact { get; set; }
        [JsonProperty(PropertyName = "agentType")]
        public string wAgentType { get; set; }
        [JsonProperty(PropertyName = "referenceRid")]
        public long wReferRid { get; set; }
        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }
        [JsonProperty(PropertyName = "mdContactCategory")]
        public string wMDContactCategory { get; set; }
        [JsonProperty(PropertyName = "typeName")]
        public string wTypeName { get; set; }
        [JsonProperty(PropertyName = "mdContactCategoryName")]
        public string wMDContactCategoryName { get; set; }
        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }
        [JsonProperty(PropertyName = "statusName")]
        public string wStatusName { get; set; }
        [JsonProperty(PropertyName = "updDatetime")]
        public DateTime? wUpdDt { get; set; }
        [JsonProperty(PropertyName = "updUsrId")]
        public string wUpdBy { get; set; }
        [JsonProperty(PropertyName = "userCName")]
        public string wUpdByCName { get; set; }
        [JsonProperty(PropertyName = "sorting")]
        public int wSorting { get; set; }
    }

    public class GetManagementMonitorListV2ResultModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }
        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }
        [JsonProperty(PropertyName = "nickName")]
        public string wNickName { get; set; }
        [JsonProperty(PropertyName = "mdBossCName")]
        public string wMDBossCName { get; set; }
        [JsonProperty(PropertyName = "mdBossNickName")]
        public string wMDBossNickName { get; set; }
        [JsonProperty(PropertyName = "agentType")]
        public string wAgentType { get; set; }
        [JsonProperty(PropertyName = "theme")]
        public string wTheme { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
        [JsonProperty(PropertyName = "itemList")]
        public List<CategoryItemModel> wCategoryList { get; set; }
        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }
        [JsonProperty(PropertyName = "mdContactCategory")]
        public string wMDContactCategory { get; set; }
        [JsonProperty(PropertyName = "refRid")]
        public long wReferRid { get; set; }
        [JsonProperty(PropertyName = "refRidStatus")]
        public string wStatus { get; set; }
        [JsonProperty(PropertyName = "refRidUpdDt")]
        public DateTime? wUpdDt { get; set; }
        [JsonProperty(PropertyName = "refRidUpdUsrId")]
        public string wUpdBy { get; set; }
        [JsonProperty(PropertyName = "refRidUpdUsrCName")]
        public string wUpdByCName { get; set; }
        [JsonProperty(PropertyName = "followList")]
        public List<AgentFollowModel> wAgentFollowList { get; set; }
    }

    public class GetManagementCategoryResultModel {
        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }
        [JsonProperty(PropertyName = "subCategory")]
        public string wSubCategory { get; set; }
        [JsonProperty(PropertyName = "categoryName")]
        public string wCategoryName { get; set; }
        [JsonProperty(PropertyName = "subCategoryName")]
        public string wSubCategoryName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }
        [JsonProperty(PropertyName = "mdContactCategory")]
        public string wMDContactCategory { get; set; }
        [JsonProperty(PropertyName = "typeName")]
        public string wTypeName { get; set; }
        [JsonProperty(PropertyName = "mdContactCategoryName")]
        public string wMDContactCategoryName { get; set; }
        [JsonProperty(PropertyName = "sorting")]
        public int wSorting { get; set; }

    }

    public class GetTeamListResultModel {
        [JsonProperty("teamRid")]
        public long wTeamRid { get; set; }
        [JsonProperty("teamName")]
        public string wTeamName { get; set; }
        [JsonProperty("deptCd")]
        public string wDeptCd { get; set; }
        [JsonProperty("numOfMember")]
        public long wNumOfMember { get; set; }
        [JsonProperty("tempGroup")]
        public string wTeamGroupID { get; set; }
    }

    public class SetAppointDinnerResultModel {
        [JsonProperty("refID")]
        public long RowID { get; set; }
    }

    public class GetAppointDinnerResultModel {
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty("agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty("agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty("nickName")]
        public string wAgentNickName { get; set; }

        [JsonProperty("mdBossCName")]
        public string wMDBossCName { get; set; }

        [JsonProperty("mdBossNickName")]
        public string wMDBossNickName { get; set; }

        [JsonProperty("agentType")]
        public string wAgentType { get; set; }

        [JsonProperty("theme")]
        public string wTheme { get; set; }

        [JsonProperty("remark")]
        public string wRemark { get; set; }

        [JsonProperty("refRidUpdUsrId")]
        public System.Nullable<long> wRefRIDUpdUsrId { get; set; }

        [JsonProperty("refRidUpdUsrCName")]
        public string wRefRIDUpdUsrCName { get; set; }
    }

    public class CategoryItemModel {
        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }
        [JsonProperty(PropertyName = "subCategory")]
        public string wSubCategory { get; set; }
    }

    public class AgentFollowModel {
        [JsonProperty(PropertyName = "deptCd")]
        public string wDeptCode { get; set; }
        [JsonProperty(PropertyName = "teamGroup")]
        public string wGroupID { get; set; }
        [JsonProperty(PropertyName = "teamRid")]
        public long? wTeamRid { get; set; }
        [JsonProperty(PropertyName = "teamName")]
        public string wTeamName { get; set; }
        [JsonProperty(PropertyName = "memberRid")]
        public long? wUsrRid { get; set; }
        [JsonProperty(PropertyName = "memberName")]
        public string wUsrCName { get; set; }
    }

    public class GetCurActiveRollTranV2Rp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<GetCurActiveRollTranDataModelV2> wLst { get; set; }
    }


    public class GetCurActiveRollTranDataModelV2 {

        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string wNickName { get; set; }

        [JsonProperty(PropertyName = "agentLevel")]
        public string wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "agentLevelFontColor")]
        public string wAgentLevelFontColor { get; set; }

        [JsonProperty(PropertyName = "agentLevelBgColor")]
        public string wagentLevelBgColor { get; set; }

        [JsonProperty(PropertyName = "agentType")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "agentTypeFontColor")]
        public string wAgentTypeFontColor { get; set; }

        [JsonProperty(PropertyName = "agentTypeBgColor")]
        public string wAgentTypeBgColor { get; set; }

        [JsonProperty(PropertyName = "agentIdentity")]
        public List<GetCurActiveRollTranDataModelV2_Agent> wAgentIdLst { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public string wTranNo { get; set; }

        [JsonProperty(PropertyName = "inDateTime")]
        public DateTime wInDateTime { get; set; }

        [JsonProperty(PropertyName = "outDateTime")]
        public DateTime? wOutDateTime { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "rollingKey")]
        public decimal wRollingKey { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "rollingKeyDetail")]
        public List<GetCurActiveRollTranDataModelV2_KeyDtl> wRollingKeyLst { get; set; }

        [JsonProperty(PropertyName = "hasOnsiteRecord")]
        public char wHasOnsiteRecord { get; set; }

        [JsonProperty(PropertyName = "hasFollowRecord")]
        public char wHasFollowRecord { get; set; }

        [JsonProperty(PropertyName = "totalRolling")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal wWinLoss { get; set; }

        [JsonProperty(PropertyName = "gamblerLocation")]
        public List<GetCurActiveRollTranDataModelV2_Location> wLocationLst { get; set; }
    }

    public class GetCurActiveRollTranDataModelV2_Agent {

        [JsonProperty(PropertyName = "dept")]
        public string wDeptCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "typeName")]
        public string wAgentTypeName { get; set; }

        [JsonProperty(PropertyName = "fontColor")]
        public string wTextColor { get; set; }

        [JsonProperty(PropertyName = "bgColor")]
        public string wBackgroundColor { get; set; }


    }

    public class GetCurActiveRollTranDataModelV2_KeyDtl {

        [JsonProperty(PropertyName = "type")]
        public string wRollTypeCode { get; set; }

        [JsonProperty(PropertyName = "typeName")]
        public string wTypeName { get; set; }

        [JsonProperty(PropertyName = "value")]
        public decimal wRollRatio { get; set; }

    }

    public class GetCurActiveRollTranDataModelV2_Location {

        [JsonProperty(PropertyName = "customerName")]
        public string wCustomerName { get; set; }

        [JsonProperty(PropertyName = "customerIdentityName")]
        public string wCustomerIdentityName { get; set; }

        [JsonProperty(PropertyName = "tableName")]
        public string wTableCName { get; set; }

        [JsonProperty(PropertyName = "position")]
        public string wSeatID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }



    }



    public class GetMDContactNotesByRollTranNoRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public GetMDContactNotesByRollTranNoResultModel wLst { get; set; }
    }

    public class GetMDContactNotesByRollTranNoResultModel {
        [JsonProperty(PropertyName = "mdContactNote")]
        public GetMDContactNotesByRollTranNoHdrModel wHdrModel { get; set; }

        [JsonProperty(PropertyName = "mdContactNoteDtl")]
        public List<GetMDContactNotesByRollTranNoDtlModel> wDtlModel { get; set; }
    }


    public class GetMDContactNotesByRollTranNoHdrModel {

        [JsonProperty(PropertyName = "rollTranNo")]
        public string wTranNo { get; set; }

        [JsonProperty(PropertyName = "hasOnsiteRecord")]
        public char wHasOnsiteRecord { get; set; }

        [JsonProperty(PropertyName = "hasFollowRecord")]
        public char wHasFollowRecord { get; set; }

        [JsonProperty(PropertyName = "contactRemark")]
        public string wContactRemark { get; set; }

        [JsonProperty(PropertyName = "onSiteRemark")]
        public string wOnSiteRemark { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string wAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "thisTimeIdentity")]
        public string wMDAgentType { get; set; }

        [JsonProperty(PropertyName = "authNickname")]
        public string wAuthNickName { get; set; }

        [JsonProperty(PropertyName = "agentInfo")]
        public List<GetMDContactNotesByRollTranNoAuthModel> wAuthModel { get; set; }


    }

    public class GetMDContactNotesByRollTranNoDtlModel {

        [JsonProperty(PropertyName = "category")]
        public string wCategory { get; set; }

        [JsonProperty(PropertyName = "option")]
        public string wOption { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "value")]
        public string wValue { get; set; }

    }


    public class GetMDContactNotesByRollTranNoAuthModel {

        [JsonProperty(PropertyName = "identity")]
        public string wIdentity { get; set; }

        [JsonProperty(PropertyName = "nickname")]
        public string wNickname { get; set; }



    }

    [JsonObject]
    [Serializable]
    [XmlRoot("Result")]
    public class GetComplaintRequestListModel {
        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [XmlAttribute]
        [JsonProperty("agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [XmlAttribute]
        [JsonProperty("agentCName")]
        public string wAgentCName { get; set; }

        [XmlAttribute]
        [JsonProperty("nickname")]
        public string wNickName { get; set; }

        [XmlAttribute]
        [JsonProperty("mdBossCName")]
        public string wMDBossCName { get; set; }

        [XmlAttribute]
        [JsonProperty("mdBossNickName")]
        public string wMDBossNickName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevel")]
        public string wAgentLevel { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelBgColor")]
        public string wAgentLevelBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelFontColor")]
        public string wAgentLevelFontColor { get; set; }

        [XmlAttribute]
        [JsonProperty("agentType")]
        public string wAgentType { get; set; }

        [XmlAttribute]
        [JsonProperty("agentTypeBgColor")]
        public string wAgentTypeBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("agentTypeFontColor")]
        public string wAgentTypeFontColor { get; set; }

        [XmlArray("AgentIdentityLst"), XmlArrayItem("AgentIdentity")]
        [JsonProperty("agentIdentity")]
        public AgentIdentityModel[] wAgentIdentity { get; set; }

        [XmlArray("ComplaintRequestLst"), XmlArrayItem("ComplaintRequest")]
        [JsonProperty("complaintRequest")]
        public RequestComplaintModel[] wComplaintRequest { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class AgentIdentityModel {
        [XmlAttribute]
        [JsonProperty("dept")]
        public string wDept { get; set; }

        [XmlAttribute]
        [JsonProperty("type")]
        public string wType { get; set; }

        [XmlAttribute]
        [JsonProperty("typeName")]
        public string wTypeName { get; set; }

        [XmlAttribute]
        [JsonProperty("bgColor")]
        public string wBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("fontColor")]
        public string wFontColor { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class RequestComplaintModel {
        [XmlAttribute]
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonProperty("type")]
        public string wType { get; set; }

        [XmlAttribute]
        [JsonProperty("recordNo")]
        public string wRefNo { get; set; }

        [XmlAttribute]
        [JsonProperty("title")]
        public string wTitle { get; set; }

        [XmlAttribute]
        [JsonProperty("remark")]
        public string wRemark { get; set; }

        [XmlAttribute]
        [JsonProperty("status")]
        public string wStatus { get; set; }

        [XmlAttribute]
        [JsonProperty("crtDt")]
        public string wCrtDt { get; set; }

        [XmlAttribute]
        [JsonProperty("updDt")]
        public string wUpdDt { get; set; }

        [XmlAttribute]
        [JsonProperty("updUsrId")]
        public string wUpdUsrId { get; set; }

        [XmlAttribute]
        [JsonProperty("updUsrCName")]
        public string wUpdUsrCName { get; set; }
    }

    [Serializable]
    [JsonObject]
    [XmlRoot("Record")]
    public class RequestFigureModel {
        [XmlAttribute]
        [JsonProperty("function")]
        public string wFunction { get; set; }

        [XmlAttribute]
        [JsonProperty("latestTime")]
        public string wLatestTime { get; set; }
    }

    public class GetAssistantMonitorSummaryModel {
        [JsonProperty("function")]
        public string wFunction { get; set; }

        [JsonProperty("value")]
        public int wCount { get; set; }
    }

    public class GetMDAgentTypeApproveListModel {
        [JsonProperty("rowID")]
        public long RowID { get; set; }

        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty("agentCode_Display")]
        public string AgentCode_Display { get; set; }

        [JsonProperty("agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty("refNo")]
        public string RefNo { get; set; }

        [JsonProperty("agentType")]
        public string AgentType { get; set; }

        [JsonProperty("recStatus")]
        public string RecStatus { get; set; }

        [JsonProperty("remark")]
        public string Remark { get; set; }

        [JsonProperty("crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty("updDT")]
        public DateTime UpdDT { get; set; }

        [JsonProperty("updCName")]
        public string UpdCName { get; set; }

        [JsonProperty("approvedCName")]
        public string ApprovedCName { get; set; }

        [JsonProperty("teamCName")]
        public string TeamCName { get; set; }

        [JsonProperty("accountTypeName")]
        public string AccountTypeName { get; set; }
    }

    public class SetMDAgentTypeApproveAgentTypeModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class GetMDAgentTeamListModel {
        [JsonProperty(PropertyName = "teamName")]
        public string TeamName { get; set; }

        [JsonProperty(PropertyName = "recStatus")]
        public char RecStatus { get; set; }

        [JsonProperty(PropertyName = "deptCName")]
        public string DeptCName { get; set; }

        [JsonProperty(PropertyName = "deptCode")]
        public string DeptCode { get; set; }

        [JsonProperty(PropertyName = "groupID")]
        public string GroupID { get; set; }
    }
    #endregion


}
