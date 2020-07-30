using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [JsonObject]
    public class GetCreditApplicationPreloadDataRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetCreditApplicationPreloadDataResultRp Result { get; set; }
    }
}