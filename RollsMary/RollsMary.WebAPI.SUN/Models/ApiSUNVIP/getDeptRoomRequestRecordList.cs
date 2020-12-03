using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNVIP {
    public class getDeptRoomRequestRecordListRt {
        [JsonProperty(PropertyName = "eventRid")]
        public long pEventRid { get; set; }

        [JsonProperty("staffFollowed")]
        public long pFollowStaffRid { get; set; }

        [JsonProperty("requestRid")]
        public long pDeptReqRoomRid { get; set; }
    }

    public class getDeptRoomRequestRecordListRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public DeptRoomReqModel[] wLst { get; set; }
    }

    [Serializable]
    [XmlRoot("Record")]
    public class DeptRoomReqModel {
        [XmlAttribute]
        [JsonProperty("requestRid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonProperty("requestNo")]
        public string wRequestNo { get; set; }

        [XmlAttribute]
        [JsonProperty("eventName")]
        public string wEventName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [XmlAttribute]
        [JsonProperty("agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [XmlAttribute]
        [JsonProperty("agentName")]
        public string wCName { get; set; }

        [XmlAttribute]
        [JsonProperty("nickName")]
        public string wNickName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelCode")]
        public string wAgentLevelCode { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevel")]
        public string wAgentLevelName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelFontColor")]
        public string wAgentLevelForeground { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelBgColor")]
        public string wAgentLevelBackground { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wAgentIdentityCode { get; set; }

        [XmlAttribute]
        [JsonProperty("agentType")]
        public string wAgentIdentityName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentTypeFontColor")]
        public string wAgentIdentityForeground { get; set; }

        [XmlAttribute]
        [JsonProperty("agentTypeBgColor")]
        public string wAgentIdentityBackground { get; set; }

        [XmlAttribute]
        [JsonProperty("hotelName")]
        public string wHotelName { get; set; }

        [XmlAttribute]
        [JsonProperty("roomName")]
        public string wRoomName { get; set; }

        [XmlAttribute]
        [JsonProperty("bigBedCount")]
        public int wBigBedCount { get; set; }

        [XmlAttribute]
        [JsonProperty("twinBedCount")]
        public int wTwinBedCount { get; set; }

        [XmlAttribute]
        [JsonProperty("setRoomCount")]
        public int wSetRoomCount { get; set; }

        [XmlAttribute]
        [JsonProperty("dayOfStay")]
        public int wDayOfStay { get; set; }

        [XmlAttribute]
        [JsonProperty("startDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wStartDate { get; set; }

        [XmlAttribute]
        [JsonProperty("endDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wEndDate { get; set; }

        [XmlAttribute]
        [JsonProperty("remark")]
        public string wRemark { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public long wFollowStaffRid { get; set; }

        [XmlAttribute]
        [JsonProperty("staffFollowedName")]
        public string wFollowStaffName { get; set; }

        [XmlAttribute]
        [JsonProperty("staffFollowedEmpNo")]
        public string wFollowStaffIDNo { get; set; }

        [XmlAttribute]
        [JsonProperty("deptFollowedCode")]
        public string wFollowDeptCode { get; set; }

        [XmlAttribute]
        [JsonProperty("deptFollowedName")]
        public string wFollowDeptName { get; set; }

        [XmlAttribute]
        [JsonProperty("isNewReqRoom")]
        public string wIsNewReqRoom { get; set; }

        [XmlAttribute]
        [JsonProperty("isCancel")]
        public string wIsCancel { get; set; }

        [XmlAttribute]
        [JsonProperty("totalAmount")]
        public decimal wTotalAmt { get; set; }

        [XmlAttribute]
        [JsonProperty("status")]
        public string wReqStatus { get; set; }

        [XmlAttribute]
        [JsonProperty("statusName")]
        public string wReqStatusName { get; set; }

        [XmlAttribute]
        [JsonProperty("isCustomerSelfOrder")]
        public string wIsCustomerOrder { get; set; }

        [JsonProperty("chatRecord")]
        public DeptRoomMsgModel[] wDeptRoomMsgLst { get; set; }

        [JsonProperty("responeRecord")]
        public DeptRoomRepModel[] wDeptRoomRepLst { get; set; }
    }

    [Serializable]
    [XmlRoot("Record")]
    public class DeptRoomRepModel {
        [XmlAttribute]
        [JsonProperty("responeRid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wRequestNo { get; set; }

        [XmlAttribute]
        [JsonProperty("hotelName")]
        public string wHotelName { get; set; }

        [XmlAttribute]
        [JsonProperty("roomName")]
        public string wRoomName { get; set; }

        [XmlAttribute]
        [JsonProperty("bigBedCount")]
        public int wBigBedCount { get; set; }

        [XmlAttribute]
        [JsonProperty("twinBedCount")]
        public int wTwinBedCount { get; set; }

        [XmlAttribute]
        [JsonProperty("setRoomCount")]
        public int wSetRoomCount { get; set; }

        [XmlAttribute]
        [JsonProperty("startDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wStartDate { get; set; }

        [XmlAttribute]
        [JsonProperty("endDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wEndDate { get; set; }

        [XmlAttribute]
        [JsonProperty("dayOfStay")]
        public int wDayOfStay { get; set; }

        [XmlAttribute]
        [JsonProperty("deptStatus")]
        public string wDeptStatus { get; set; }

        [XmlAttribute]
        [JsonProperty("deptStatusName")]
        public string wDeptStatusName { get; set; }

        [XmlAttribute]
        [JsonProperty("responeStatus")]
        public string wRepStatus { get; set; }

        [XmlAttribute]
        [JsonProperty("responeStatusName")]
        public string wStatusName { get; set; }

        [XmlAttribute]
        [JsonProperty("remark")]
        public string wRemark { get; set; }

        [XmlAttribute]
        [JsonProperty("isApproved")]
        public string wIsApproved { get; set; }

        [XmlAttribute]
        [JsonProperty("totalAmount")]
        public decimal wTotalAmount { get; set; }
    }

    [Serializable]
    [XmlRoot("Record")]
    public class DeptRoomMsgModel {
        [XmlAttribute]
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wRequestNo { get; set; }

        [XmlAttribute]
        [JsonProperty("sendDatetime")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd HH:mm:ss")]
        public DateTime wSendDate { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wSender { get; set; }

        [XmlAttribute]
        [JsonProperty("senderName")]
        public string wSenderName { get; set; }

        [XmlAttribute]
        [JsonProperty("senderEmpNo")]
        public string wSenderEmpNo { get; set; }

        [XmlAttribute]
        [JsonProperty("senderDeptCode")]
        public string wSenderDept { get; set; }

        [XmlAttribute]
        [JsonProperty("senderDeptName")]
        public string wSenderDeptName { get; set; }

        [XmlAttribute]
        [JsonProperty("content")]
        public string wMessage { get; set; }

        [XmlAttribute]
        [JsonProperty("file")]
        public string wFile { get; set; }
    }

    public class getDeptRoomOptionSetRp : SUNVIPApiResponseBase {
        [JsonProperty("deptStatus")]
        public DeptRoomOptionModel[] wDeptStatusLst { get; set; }

        [JsonProperty("responeStatus")]
        public DeptRoomOptionModel[] wResponeStatusLst { get; set; }

        [JsonProperty("requestStatus")]
        public DeptRoomOptionModel[] wRequestStatusLst { get; set; }

        [JsonProperty("agentLevel")]
        public DeptRoomOptionModel[] wAgentLevelLst { get; set; }
    }

    public class DeptRoomOptionModel {
        [JsonProperty("code")]
        public string wCode { get; set; }

        [JsonProperty("name")]
        public string wTitle { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }
    }

    public class getDeptRoomRequestEventListRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public DeptRoomEventModel[] wEventLst { get; set; }
    }

    public class DeptRoomEventModel {
        [JsonProperty("eventRid")]
        public long wEventRid { get; set; }

        [JsonProperty("name")]
        public string wName { get; set; }

        [JsonProperty("code")]
        public string wCode { get; set; }

        [JsonProperty("startDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wStartDate { get; set; }

        [JsonProperty("endDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wEndDate { get; set; }

        [JsonProperty("allowRequestStartDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime? wBookingStartDate { get; set; }

        [JsonProperty("allowRequestEndDate")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime? wBookingEndDate { get; set; }
    }

    public class setDeptRoomResponeStatusRt {
        [JsonProperty("responeRid")]
        public long pDeptRespRoomRid { get; set; }

        [JsonProperty("deptStatus")]
        public string pDeptStatus { get; set; }

        [JsonProperty("remark")]
        public string pRemark { get; set; }

        [JsonProperty("updUsrId")]
        public long pUpdBy { get; set; }
    }

    public class setDeptRoomResponeStatusRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public DeptRoomResponeModel wRoomRespone { get; set; }
    }

    public class DeptRoomResponeModel {
        [JsonProperty("rowid")]
        public long RowID { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("Filter")]
    public class GetDeptRoomSummaryReportRt {
        [XmlAttribute]
        [JsonProperty("adAccount")]
        public string pADAccount { get; set; }

        [XmlAttribute]
        [JsonProperty("region")]
        public string pRegion { get; set; }

        [XmlAttribute]
        [JsonProperty("longRoom")]
        public string pLongRoom { get; set; }

        [XmlAttribute]
        [JsonProperty("hotelRID")]
        public long pHotelRID { get; set; }

        [XmlAttribute]
        [JsonProperty("startDate")]
        public string pStartDate { get; set; }

        [XmlAttribute]
        [JsonProperty("endDate")]
        public string pEndDate { get; set; }
    }

    public class GetDeptRoomSummaryReportRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public string wResult { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("Filter")]
    public class GetAgentRollingRoomCntSMSRt {
        [XmlAttribute]
        [JsonProperty("lunarCalendar")]
        public string pLunarCalendar { get; set; }

        [XmlAttribute]
        [JsonProperty("firstStartDate")]
        public string pFirstStartDate { get; set; }

        [XmlAttribute]
        [JsonProperty("firstEndDate")]
        public string pFirstEndDate { get; set; }

        [XmlAttribute]
        [JsonProperty("secondStartDate")]
        public string pSecondStartDate { get; set; }

        [XmlAttribute]
        [JsonProperty("secondEndDate")]
        public string pSecondEndDate { get; set; }
    }

    public class GetAgentRollingRoomCntSMSRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public string wResult { get; set; }
    }

    [JsonObject]
    public class GetDeptRoomRequestChatImageRt {
        [JsonProperty("file")]
        public string pFileStreamID { get; set; }
    }

    public class GetDeptRoomRequestChatImageRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public string wResult { get; set; }
    }

    public class SendSunPeopleIMMessageRt {
        [JsonProperty("requestNo")]
        public string pRequestNo { get; set; }

        [JsonProperty("sender")]
        public string pSender { get; set; }
    }

    public class SendSunPeopleIMMessageRp : SUNVIPApiResponseBase {

    }

    public class GetDeptRoomPriceRt {
        [JsonProperty("requestNoRid")]
        public long pDeptRespRoomRID { get; set; }
    }

    public class GetDeptRoomPriceRp : SUNVIPApiResponseBase {
        [JsonProperty("result")]
        public GetDeptRoomPriceResult[] wResult { get; set; }
    }

    public class GetDeptRoomPriceResult {
        [JsonProperty("date")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wDate { get; set; }

        [JsonProperty("currency")]
        public string wCurrCode { get; set; }

        [JsonProperty("price")]
        public decimal wPrice { get; set; }

        [JsonProperty("roomCount")]
        public int wRoomQty { get; set; }
    }


    public class DateTimeConverter : IsoDateTimeConverter {
        private IsoDateTimeConverter dtConverter;

        public DateTimeConverter(string pDateTimeFormat) {
            dtConverter = new IsoDateTimeConverter { DateTimeFormat = pDateTimeFormat };
        }

        public override object ReadJson(JsonReader reader, Type objectType, object existingValue, JsonSerializer serializer) {
            return base.ReadJson(reader, objectType, existingValue, serializer);
        }

        public override void WriteJson(JsonWriter writer, object value, JsonSerializer serializer) {
            dtConverter.WriteJson(writer, value, serializer);
        }
    }
}