using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [JsonObject]
    public class GetShareApplicationPreloadDataRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetShareApplicationPreloadDataResultRp Result { get; set; }
    }
}