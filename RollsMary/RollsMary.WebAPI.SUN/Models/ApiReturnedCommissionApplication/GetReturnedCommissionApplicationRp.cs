using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [JsonObject]
    public class GetReturnedCommissionApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetReturnedCommissionApplicationResultRp Result { get; set; }
    }
}