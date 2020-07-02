using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    [JsonObject]
    public class GetSpecificCommissionApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetSpecificCommissionApplicationResultRp Result { get; set; }
    }
}