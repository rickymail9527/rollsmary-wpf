using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    [JsonObject]
    public class GetAgentLatestAccountApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestAccountApplicationResultRp Result { get; set; }
    }
}