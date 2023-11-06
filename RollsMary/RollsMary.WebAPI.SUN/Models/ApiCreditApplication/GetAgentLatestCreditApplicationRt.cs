using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [JsonObject]
    [Validator(typeof(GetAgentLatestCreditApplicationRtValidator))]
    public class GetAgentLatestCreditApplicationRt : GetAgentLatestAgentApplicationRt {
        [JsonProperty("subRecType")]
        public SubRecType SubRecType { get; set; }
    }
}