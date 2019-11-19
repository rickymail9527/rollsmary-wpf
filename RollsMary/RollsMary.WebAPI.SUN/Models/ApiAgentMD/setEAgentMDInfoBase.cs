using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [JsonObject]
    [Validator(typeof(SetEAgentMDInfoBaseValidator))]
    public abstract class SetEAgentMDInfoBase {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}