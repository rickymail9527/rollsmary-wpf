using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    [JsonObject]
    public class GetPointApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetPointApplicationResultRp Result { get; set; }
    }
}