using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [JsonObject]
    public class GetAgentLatestShareApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestShareApplicationResultRp Result { get; set; }
    }
}