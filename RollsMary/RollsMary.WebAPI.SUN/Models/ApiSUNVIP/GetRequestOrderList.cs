using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNVIP {
    [JsonObject]
    [Serializable]
    [XmlRoot("Filter")]
    public class GetRequestOrderListRt {
        [JsonProperty("requestStaffRid")]
        [XmlAttribute("wReqUserRid")]
        public long pRequestStaff { get; set; }

        [JsonProperty("type")]
        [XmlAttribute("wBookingType")]
        public string pBookingType { get; set; }

        [JsonProperty("startDate")]
        [XmlAttribute("wStartDate")]
        public string pStartDate { get; set; }

        [JsonProperty("requestRid")]
        [XmlAttribute("wReqBookingRid")]
        public long pReqBookingRid { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("DataSet")]
    public class GetRequestOrderListRp : SUNVIPApiResponseBase {
        [JsonProperty("hotel")]
        [XmlArray("HotelLst"), XmlArrayItem("Record")]
        public HotelOrderModel[] HotelLst { get; set; }
    }

    public class HotelOrderModel {
        [JsonProperty("requestRid")]
        [XmlAttribute]
        public long wReqBookingRID { get; set; }

        [JsonIgnore]
        [XmlAttribute]
        public string wBookingType { get; set; }

        [JsonProperty("requestNoRid")]
        [XmlAttribute]
        public long wDeptReqRoomRID { get; set; }

        [JsonProperty("requestNo")]
        [XmlAttribute]
        public string wDeptReqRoomNo { get; set; }

        [JsonProperty("agentCodeIn")]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [JsonProperty("agentCodeDisplay")]
        [XmlAttribute]
        public string wAgentCode_Display { get; set; }

        [JsonProperty("agentName")]
        [XmlAttribute]
        public string wAgentCName { get; set; }

        [JsonProperty("nickName")]
        [XmlAttribute]
        public string wAgentNickName { get; set; }

        [JsonProperty("agentLevelCode")]
        [XmlAttribute]
        public string wAgentLevelCd { get; set; }

        [JsonProperty("agentLevel")]
        [XmlAttribute]
        public string wAgentLevelName { get; set; }

        [JsonProperty("agentLevelFontColor")]
        [XmlAttribute]
        public string wAgentLevelFontColor { get; set; }

        [JsonProperty("agentLevelBgColor")]
        [XmlAttribute]
        public string wAgentLevelBgColor { get; set; }

        [JsonIgnore]
        [XmlAttribute]
        public string wAgentTypeCd { get; set; }

        [JsonProperty("agentType")]
        [XmlAttribute]
        public string wAgentTypeName { get; set; }

        [JsonProperty("agentTypeFontColor")]
        [XmlAttribute]
        public string wAgentTypeFontColor { get; set; }

        [JsonProperty("agentTypeBgColor")]
        [XmlAttribute]
        public string wAgentTypeBgColor { get; set; }

        [XmlArray("AgentIdentityLst"), XmlArrayItem("AgentIdentity")]
        [JsonProperty("agentIdentity")]
        public AgentIdentityModel[] wAgentIdentity { get; set; }

        [JsonProperty("hotelName")]
        [XmlAttribute]
        public string wHotelName { get; set; }

        [JsonProperty("bigBedCount")]
        [XmlAttribute]
        public int wBigBedRoomQty { get; set; }

        [JsonProperty("twinBedCount")]
        [XmlAttribute]
        public int wTwinBedRoomQty { get; set; }

        [JsonProperty("setRoomCount")]
        [XmlAttribute]
        public int wSuiteRoom1Qty { get; set; }

        [JsonProperty("setRoomCount2")]
        [XmlAttribute]
        public int wSuiteRoom2Qty { get; set; }

        [JsonProperty("setRoomCount3")]
        [XmlAttribute]
        public int wSuiteRoom3Qty { get; set; }

        [JsonProperty("dayOfStay")]
        [XmlAttribute]
        public int wDayOfSet { get; set; }

        [JsonProperty("startDate")]
        [XmlAttribute]
        public string wCheckInDate { get; set; }

        [JsonProperty("endDate")]
        [XmlAttribute]
        public string wCheckOutDate { get; set; }

        [JsonProperty("remark")]
        [XmlAttribute]
        public string wRemark { get; set; }

        [JsonProperty("staffFollowedRid")]
        [XmlAttribute]
        public long wFollowUserRid { get; set; }

        [JsonProperty("staffFollowedName")]
        [XmlAttribute]
        public string wFollowUserName { get; set; }

        [JsonProperty("deptFollowedCode")]
        [XmlAttribute]
        public string wFollowDeptCd { get; set; }

        [JsonProperty("deptFollowedName")]
        [XmlAttribute]
        public string wFollowDeptName { get; set; }

        [JsonProperty("requestStaffRid")]
        [XmlAttribute]
        public long wReqUserRid { get; set; }

        [JsonProperty("requestStaff")]
        [XmlAttribute]
        public string wReqUserName { get; set; }

        [JsonProperty("status")]
        [XmlAttribute]
        public string wReqStatus { get; set; }

        [JsonProperty("statusName")]
        [XmlAttribute]
        public string wReqStatusName { get; set; }

        [JsonProperty("creatDatetime")]
        [XmlAttribute]
        public string wCrtDT { get; set; }

        [JsonProperty("modifyDatetime")]
        [XmlAttribute]
        public string wUpdDT { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("Record")]
    public class SetRequestOrderRt {
        [JsonProperty("type")]
        [XmlAttribute]
        public string wBookingType { get; set; }

        [JsonProperty("agentCodeIn")]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [JsonProperty("hotelRid")]
        [XmlAttribute]
        public long wHotelRid { get; set; }

        [JsonProperty("roomRid")]
        [XmlAttribute]
        public long wHotelRoomRid { get; set; }

        [JsonProperty("startDate")]
        [XmlAttribute]
        public string wCheckInDate { get; set; }

        [JsonProperty("endDate")]
        [XmlAttribute]
        public string wCheckOutDate { get; set; }

        [JsonProperty("bigBedCount")]
        [XmlAttribute]
        public int wBigBedRoomQty { get; set; }

        [JsonProperty("twinBedCount")]
        [XmlAttribute]
        public int wTwinBedRoomQty { get; set; }

        [JsonProperty("setRoomCount")]
        [XmlAttribute]
        public int wSuiteRoom1Qty { get; set; }

        [JsonProperty("setRoomCount2")]
        [XmlAttribute]
        public int wSuiteRoom2Qty { get; set; }

        [JsonProperty("setRoomCount3")]
        [XmlAttribute]
        public int wSuiteRoom3Qty { get; set; }

        [JsonProperty("remark")]
        [XmlAttribute]
        public string wRemark { get; set; }

        [JsonProperty("requestStaffRid")]
        [XmlAttribute]
        public long wReqUserRid { get; set; }

        [JsonIgnore]
        [XmlAttribute]
        public long wUpdBy => wReqUserRid;
    }

    [JsonObject]
    public class SetRequestOrderRp : SUNVIPApiResponseBase {
        [JsonProperty("requestRid")]
        public long wReqBookingRid { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("Record")]
    public class VoidRequestOrderRt {
        [JsonProperty("requestRid")]
        [XmlAttribute]
        public long wReqBookingRid { get; set; }

        [JsonProperty("updBy")]
        [XmlAttribute]
        public long wUpdBy { get; set; }
    }

    public class VoidRequestOrderRp : SUNVIPApiResponseBase {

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

    public class GetRequestOrderOptionListRt {
        [JsonProperty("langCd")]
        public string pLangCd { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("OptionLst")]
    public class GetRequestOrderOptionListRp : SUNVIPApiResponseBase {
        [JsonProperty("requestType")]
        [XmlArray("BookingTypeLst"), XmlArrayItem("BookingType")]
        public BookingTypeModel[] wBookingTypeLst { get; set; }

        [JsonProperty("requestStatus")]
        [XmlArray("BookingStatusLst"), XmlArrayItem("BookingStatus")]
        public BookingStatusModel[] wBookingStatusLst { get; set; }

        [JsonProperty("hotel")]
        [XmlArray("HotelLst"), XmlArrayItem("Hotel")]
        public HotelModel[] wHotelLst { get; set; }

        [JsonProperty("requestor")]
        [XmlArray("UserLst"), XmlArrayItem("User")]
        public UserModel[] wUserLst { get; set; }
    }

    [Serializable]
    public class BookingTypeModel {
        [XmlAttribute]
        [JsonProperty("code")]
        public string wCode { get; set; }

        [XmlAttribute]
        [JsonProperty("name")]
        public string wTitle { get; set; }
    }

    [Serializable]
    public class BookingStatusModel {
        [XmlAttribute]
        [JsonProperty("code")]
        public string wCode { get; set; }

        [XmlAttribute]
        [JsonProperty("name")]
        public string wTitle { get; set; }
    }

    [Serializable]
    public class HotelModel {
        [XmlAttribute]
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonProperty("code")]
        public string wCode { get; set; }

        [XmlAttribute]
        [JsonProperty("region")]
        public string wRegion { get; set; }

        [XmlAttribute]
        [JsonProperty("cname")]
        public string wCName { get; set; }

        [XmlAttribute]
        [JsonProperty("ename")]
        public string wEName { get; set; }
    }

    [Serializable]
    public class UserModel {
        [XmlAttribute]
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonProperty("userId")]
        public string wUsrId { get; set; }

        [XmlAttribute]
        [JsonProperty("cname")]
        public string wCName { get; set; }

        [XmlAttribute]
        [JsonProperty("ename")]
        public string wEName { get; set; }

        [XmlAttribute]
        [JsonProperty("dept")]
        public string wDept { get; set; }

        [XmlAttribute]
        [JsonProperty("dept_CRM")]
        public string wDept_CRM { get; set; }
    }
}