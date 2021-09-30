using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    [Validator(typeof(GetAgentLatestAgentApplicationRtValidator))]
    public class GetAgentLatestAgentApplicationRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}