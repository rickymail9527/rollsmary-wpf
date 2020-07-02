using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [JsonObject]
    public class GetAgentLatestReturnedCommissionApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAgentLatestReturnedCommissionApplicationResultRp Result { get; set; }
    }
}