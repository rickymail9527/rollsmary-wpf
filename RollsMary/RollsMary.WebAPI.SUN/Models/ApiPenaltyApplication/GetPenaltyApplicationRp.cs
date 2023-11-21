using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    [JsonObject]
    public class GetPenaltyApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetPenaltyApplicationResultRp Result { get; set; }
    }
}