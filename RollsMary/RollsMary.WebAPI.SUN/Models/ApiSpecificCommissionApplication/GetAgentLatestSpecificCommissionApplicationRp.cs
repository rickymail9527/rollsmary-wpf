using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    [JsonObject]
    public class GetAgentLatestSpecificCommissionApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestSpecificCommissionApplicationResultRp Result { get; set; }
    }
}