using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    public class GetReturnedCommissionAndPenaltyApplicationPreloadDataRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp Result { get; set; }
    }
}