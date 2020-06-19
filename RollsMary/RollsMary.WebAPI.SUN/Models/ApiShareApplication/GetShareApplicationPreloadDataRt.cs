using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.ShareApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [JsonObject]
    [Validator(typeof(GetShareApplicationPreloadDataRtValidator))]
    public class GetShareApplicationPreloadDataRt {
        [JsonProperty("userRID")]
        public long UserRID { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
    }
}