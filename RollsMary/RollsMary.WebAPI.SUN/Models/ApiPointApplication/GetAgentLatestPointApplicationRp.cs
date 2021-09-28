using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    [JsonObject]
    public class GetAgentLatestPointApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestPointApplicationResultRp Result { get; set; }
    }
}