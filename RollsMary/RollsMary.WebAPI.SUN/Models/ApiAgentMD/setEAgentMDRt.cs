using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    public class SetEAgentMDRt {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public long DeptRid = 0;
        [XmlAttribute]
        [JsonIgnore]
        public long TeamRid = 0;
        [XmlAttribute]
        [JsonIgnore]
        public long FollowBy = 0;
        [XmlAttribute]
        [JsonIgnore]
        public DateTime CurDateTime = DateTime.Now;
        [XmlAttribute]
        [JsonIgnore]
        public long AuthBy = 0;
        [XmlAttribute]
        [JsonIgnore]
        public DateTime AuthDt = DateTime.Now;
        //[XmlAttribute]
        //[JsonProperty("editCount")]
        //public long EditCount { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime FollowDt = DateTime.Now;
        [XmlAttribute]
        [JsonIgnore]
        public string RecStatus = "C";
        [XmlAttribute]
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime UpdDt = DateTime.Now;
        [XmlAttribute]
        [JsonProperty("idNo")]
        public string IDNo { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus Recordstatus { get; set; }
    }
}