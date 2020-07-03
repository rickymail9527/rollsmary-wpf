using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    [Validator(typeof(GetReturnedCommissionAndPenaltyApplicationPreloadDataRtValidator))]
    public class GetReturnedCommissionAndPenaltyApplicationPreloadDataRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}