using Newtonsoft.Json;
using System;
using System.Collections.Generic;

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
        [JsonProperty(PropertyName = "requestUserId")]
        public string wUsrId { get; set; }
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
        [JsonProperty(PropertyName = "requestUserId")]
        public string wUsrId { get; set; }
        [JsonProperty(PropertyName = "category")]
        public string wExpCategory { get; set; }
        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }
    }

    public class EditActivityRt {
        [JsonProperty(PropertyName = "activityRowid")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "reminder")]
        public string wReminder { get; set; }
        [JsonProperty(PropertyName = "reminderDatetime")]
        public DateTime wReminderDt { get; set; }
        [JsonProperty(PropertyName = "tripRowid")]
        public long wTripRid { get; set; }
        [JsonProperty(PropertyName = "requestUserId")]
        public string wUsrId { get; set; }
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

    public class GetMDContactNotesByRowIDRt {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string pRollTranNo { get; set; }

        [JsonProperty(PropertyName = "rowId")]
        public long? pRowID { get; set; }
    }

    public class SetProcessMDContactNotesRt {

        [JsonProperty(PropertyName = "wMDContactNote")]
        public SetMDContactNotesDataModel wHeader { get; set; }

        [JsonProperty(PropertyName = "wMDContactNoteDtl")]
        public List<MDContactNoteDtlDataModel> wDtl { get; set; }
    }

    public class GetAgentActivityByDateRt {
        [JsonProperty(PropertyName = "agentList")]
        public List<AgentModel> pAgentList { get; set; }

        [JsonProperty(PropertyName = "fmDate")]
        public SetMDContactNotesDataModel pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public SetMDContactNotesDataModel pToDate { get; set; }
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

    public class SetProcessMDContactNotesRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public SetTripEventResultModel result { get; set; }
    }

    public class GetAgentActivityByDateRp {
        [JsonProperty(PropertyName = "agentList")]
        List<GetAgentActivityByDateDataModel> wAgentActivityByDateLst { get; set; }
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

        [JsonProperty(PropertyName = "wMDContactNotesRid")]
        public long wMDContactNotesRid { get; set; }

        [JsonProperty(PropertyName = "wCategory")]
        public string wCategory { get; set; }

        [JsonProperty(PropertyName = "wOption")]
        public string wOption { get; set; }

        [JsonProperty(PropertyName = "wValue")]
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
    }

    public class AgentModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
    }

    public class GetAgentActivityByDateDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCodeIn_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentMDBossCName")]
        public string wAgentMDBossCName { get; set; }

        [JsonProperty(PropertyName = "isOnfloor")]
        public string wIsOnfloor { get; set; }

        [JsonProperty(PropertyName = "taskList")]
        public List<ActivityModel> wActivityLst { get; set; }
    }

    public class ActivityModel {
        [JsonProperty(PropertyName = "activityRowId")]
        public long wActivityRowId { get; set; }

        [JsonProperty(PropertyName = "isFullControlBySunpeople")]
        public string wIsFullControlBySunpeople { get; set; }

        [JsonProperty(PropertyName = "reminder")]
        public string wReminder { get; set; }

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

        [JsonProperty(PropertyName = "tripName")]
        public string wTripName { get; set; }
    }
    #endregion

}

