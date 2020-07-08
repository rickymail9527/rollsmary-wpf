using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [JsonObject]
    public class GetAgentLatestCreditApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestCreditApplicationResultRp Result { get; set; }
    }
}