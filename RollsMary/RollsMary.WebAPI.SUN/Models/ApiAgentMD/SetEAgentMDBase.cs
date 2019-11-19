using Newtonsoft.Json;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    public abstract class SetEAgentMDBase {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}