using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentMD;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Validator(typeof(SetEAgentMDBaseValidator))]
    public abstract class SetEAgentMDBase {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}