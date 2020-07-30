using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    [Validator(typeof(GetCreditControlContactPastSolutionRtValidator))]
    public class GetCreditControlContactPastSolutionRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("isShowAll")]
        public bool IsShowAll { get; set; }
    }
}