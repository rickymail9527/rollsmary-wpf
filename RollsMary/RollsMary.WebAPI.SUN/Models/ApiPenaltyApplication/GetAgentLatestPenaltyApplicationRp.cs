using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    [JsonObject]
    public class GetAgentLatestPenaltyApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestPenaltyApplicationResultRp Result { get; set; }
    }
}