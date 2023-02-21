using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    [Validator(typeof(GetCreditControlRtValidator))]
    public class GetCreditControlRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}