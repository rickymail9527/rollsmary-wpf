using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.Agent;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    [Validator(typeof(GetAgentRtValidator))]
    public class GetAgentRt
    {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}