using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [JsonObject]
    public class GetReturnedCommissionApplicationPreloadDataRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetReturnedCommissionApplicationPreloadDataResultRp Result { get; set; }
    }
}