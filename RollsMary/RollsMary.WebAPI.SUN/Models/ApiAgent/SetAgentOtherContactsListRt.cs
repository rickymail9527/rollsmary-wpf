using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.Agent;
using System.Xml.Serialization;
namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    [Validator(typeof(SetAgentOtherContactsListRtValidator))]
    public class SetAgentOtherContactsListRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
        [JsonProperty("agentOtherContactsList")]
        public SetAgentOtherContacts[] AgentOtherContactsList { get; set; }
    }
}