using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public abstract class SetEAgentMDBase
    {
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonProperty("updBy")]
        public long wUpdBy { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus wRecordstatus { get; set; }
    }
}