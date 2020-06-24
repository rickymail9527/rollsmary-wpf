using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    [JsonObject]
    public class GetAccountApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetAccountApplicationResultRp Result { get; set; }
    }
}