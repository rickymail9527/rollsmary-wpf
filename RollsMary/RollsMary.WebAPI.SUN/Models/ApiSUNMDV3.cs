using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.V3 {
    #region 投訴/意見/需求
    [JsonObject]
    [Serializable]
    [XmlRoot("Filter")]
    public class GetComplaintRequestListRt {
        [JsonProperty("adAccount")]
        [XmlAttribute]
        public string pADAccount { get; set; }

        [JsonProperty("type")]
        [XmlAttribute]
        public string pType { get; set; }

        [JsonProperty("keyword")]
        [XmlAttribute]
        public string pKeyword { get; set; }

        [JsonProperty("status")]
        [XmlAttribute]
        public string pStatus { get; set; }

        [JsonProperty("pageSize")]
        [XmlIgnore]
        public int pPageSize { get; set; }

        [JsonProperty("pageNum")]
        [XmlIgnore]
        public int pPageNum { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class GetComplaintRequestListRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public GetComplaintRequestListResult wResult { get; set; }
    }

    [JsonObject]
    [Serializable]
    [XmlRoot("Result")]
    public class GetComplaintRequestListResult {
        [JsonProperty("count")]
        [XmlElement("Count")]
        public ComplaintRequestCountResult Count { get; set; }

        [JsonProperty("record")]
        [XmlArray("DataSet"), XmlArrayItem("Record")]
        public GetComplaintRequestResult[] wLst { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class ComplaintRequestCountResult {
        [JsonProperty("complaint")]
        [XmlElement("Complaint")]
        public ComplaintCountResult wComplaint { get; set; }

        [JsonProperty("advice")]
        [XmlElement("Advice")]
        public AdviceRequestCountResult wAdvice { get; set; }

        [JsonProperty("request")]
        [XmlElement("Request")]
        public AdviceRequestCountResult wRequest { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class ComplaintCountResult {
        [JsonProperty]
        [XmlAttribute]
        public int UNTREATED { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int PROGRESS { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int RESOLVED { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int CANCEL { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class AdviceRequestCountResult {
        [JsonProperty]
        [XmlAttribute]
        public int OPEN { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int INPROGRESS { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int CLOSE { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int REJECT { get; set; }

        [JsonProperty]
        [XmlAttribute]
        public int CANCEL { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class GetComplaintRequestResult {
        [JsonProperty("rowid")]
        [XmlAttribute]
        public long RowID { get; set; }

        [JsonProperty("type")]
        [XmlAttribute]
        public string wType { get; set; }

        [JsonProperty("logRid")]
        [XmlAttribute]
        public long wLogRid { get; set; }

        [JsonProperty("recordNo")]
        [XmlAttribute]
        public string wRefNo { get; set; }

        [JsonProperty("title")]
        [XmlAttribute]
        public string wTitle { get; set; }

        [JsonProperty("remark")]
        [XmlAttribute]
        public string wRemark { get; set; }

        [JsonProperty("newStatus")]
        [XmlAttribute]
        public string wNewStatus { get; set; }

        [JsonProperty("oldStatus")]
        [XmlAttribute]
        public string wOldStatus { get; set; }

        [JsonProperty("crtDt")]
        [XmlAttribute]
        public string wCrtDt { get; set; }

        [JsonProperty("updDt")]
        [XmlAttribute]
        public string wUpdDt { get; set; }

        [JsonProperty("updUsrId")]
        [XmlAttribute]
        public string wUpdUsrId { get; set; }

        [JsonProperty("updUsrCName")]
        [XmlAttribute]
        public string wUpdUsrCName { get; set; }

        [JsonProperty("isNew")]
        [XmlAttribute]
        public string wIsNew { get; set; }

        [JsonProperty("agentCodeIn")]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [JsonProperty("agentCodeDisplay")]
        [XmlAttribute]
        public string wAgentCode_Display { get; set; }

        [JsonProperty("agentCName")]
        [XmlAttribute]
        public string wAgentCName { get; set; }

        [JsonProperty("nickname")]
        [XmlAttribute]
        public string wNickName { get; set; }

        [JsonProperty("mdBossCName")]
        [XmlAttribute]
        public string wMDBossCName { get; set; }

        [JsonProperty("mdBossNickName")]
        [XmlAttribute]
        public string wMDBossNickName { get; set; }

        [JsonProperty("agentLevel")]
        [XmlAttribute]
        public string wAgentLevel { get; set; }

        [JsonProperty("agentLevelBgColor")]
        [XmlAttribute]
        public string wAgentLevelBgColor { get; set; }

        [JsonProperty("agentLevelFontColor")]
        [XmlAttribute]
        public string wAgentLevelFontColor { get; set; }

        [JsonProperty("agentType")]
        [XmlAttribute]
        public string wAgentType { get; set; }

        [JsonProperty("agentTypeBgColor")]
        [XmlAttribute]
        public string wAgentTypeBgColor { get; set; }

        [JsonProperty("agentTypeFontColor")]
        [XmlAttribute]
        public string wAgentTypeFontColor { get; set; }

        [JsonProperty("agentIdentity")]
        [XmlArray("AgentIdentityLst"), XmlArrayItem("AgentIdentity")]
        public AgentIdentityModel[] wAgentIdentity { get; set; }
    }

    [JsonObject]
    [Serializable]
    public class AgentIdentityModel {
        [JsonProperty("dept")]
        [XmlAttribute]
        public string wDept { get; set; }

        [JsonProperty("type")]
        [XmlAttribute]
        public string wType { get; set; }

        [JsonProperty("typeName")]
        [XmlAttribute]
        public string wTypeName { get; set; }

        [JsonProperty("bgColor")]
        [XmlAttribute]
        public string wBgColor { get; set; }

        [JsonProperty("fontColor")]
        [XmlAttribute]
        public string wFontColor { get; set; }
    }
    #endregion
}