using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.Agent;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    [JsonObject]
    [Validator(typeof(GetAgentOtherContactsListRtValidator))]
    public class GetAgentOtherContactsListRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}