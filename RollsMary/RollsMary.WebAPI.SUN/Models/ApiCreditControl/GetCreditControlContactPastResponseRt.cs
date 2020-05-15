using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    [Validator(typeof(GetCreditControlContactPastResponseRtValidator))]
    public class GetCreditControlContactPastResponseRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("isShowAll")]
        public bool IsShowAll { get; set; }
    }
}