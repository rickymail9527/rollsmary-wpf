using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [JsonObject]
    [Validator(typeof(GetEAgentMDLstRtValidator))]
    public class GetEAgentMDLstRt
    {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}