using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    public class SetEAgentMDRt
    {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public long wDeptRid = 0;
        [XmlAttribute]
        [JsonIgnore]
        public long wTeamRid = 0;
        [XmlAttribute]
        [JsonIgnore]
        public long wFollowBy = 0;
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wCurDateTime = DateTime.Now;
        [XmlAttribute]
        [JsonProperty("authBy")]
        public long wAuthBy { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wAuthDt = DateTime.Now;
        //[XmlAttribute]
        //[JsonProperty("editCount")]
        //public long wEditCount { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wFollowDt = DateTime.Now;
        [XmlAttribute]
        [JsonIgnore]
        public string wStatus = "C";
        [XmlAttribute]
        [JsonProperty("updBy")]
        public long wUpdBy { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wUpdDt = DateTime.Now;
        [XmlAttribute]
        [JsonProperty("idNo")]
        public string wIDNo { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus wRecordstatus { get; set; }
    }
}