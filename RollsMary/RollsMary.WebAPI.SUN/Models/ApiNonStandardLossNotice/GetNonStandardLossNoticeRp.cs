using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    public class GetNonStandardLossNoticeRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GetNonStandardLossNoticeBaseRp Result { get; set; }
    }
}