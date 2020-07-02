using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [JsonObject]
    public class GetShareApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetShareApplicationResultRp Result { get; set; }
    }
}