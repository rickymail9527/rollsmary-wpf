using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.V2 {

    #region 投訴/需求
    public class GetComplaintRequestListRt {
        [JsonProperty("adAccount")]
        public string pADAccount { get; set; }

        [JsonProperty("includeReaded")]
        public string pIncludeReaded { get; set; }
    }

    public class GetAssistantMonitorSummaryRt {
        [JsonProperty("adAccount")]
        public string pADAccount { get; set; }

        [JsonProperty("requestFigure")]
        public List<string> pRequestFigureLst { get; set; }
    }

    public class SetUserReadRecordRt {
        [JsonProperty("adAccount")]
        public string pADAccount { get; set; }

        [JsonProperty("readAll")]
        public string pReadAll { get; set; }

        [JsonProperty("readRecords")]
        public UserReadRecordModel[] pReadRecordLst { get; set; }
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

    public class SetUserReadRecordRp : SUNMDApiResponseBase {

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
        [JsonProperty("logRid")]
        public long wLogRid { get; set; }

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
        [JsonProperty("newStatus")]
        public string wNewStatus { get; set; }

        [XmlAttribute]
        [JsonProperty("oldStatus")]
        public string wOldStatus { get; set; }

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

        [XmlAttribute]
        [JsonProperty("isNew")]
        public string wIsNew { get; set; }
    }

    public class GetAssistantMonitorSummaryModel {
        [JsonProperty("function")]
        public string wFunction { get; set; }

        [JsonProperty("value")]
        public int wCount { get; set; }
    }

    [Serializable]
    [JsonObject]
    [XmlRoot("Record")]
    public class UserReadRecordModel {
        [XmlAttribute]
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [XmlAttribute]
        [JsonProperty("type")]
        public string wType { get; set; }

        [XmlAttribute]
        [JsonProperty("logRid")]
        public long wLogRid { get; set; }
    }
    #endregion
}