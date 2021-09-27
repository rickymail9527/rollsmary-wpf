using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [JsonObject]
    [Validator(typeof(GetCreditApplicationPreloadDataRtValidator))]
    public class GetCreditApplicationPreloadDataRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("subRecType")]
        public SubRecType SubRecType { get; set; }
        [JsonProperty("subType")]
        public string SubType { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
    }
}