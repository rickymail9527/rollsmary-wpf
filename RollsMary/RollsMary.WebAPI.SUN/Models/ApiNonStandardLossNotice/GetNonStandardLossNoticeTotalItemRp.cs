using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    public class GetNonStandardLossNoticeTotalItemRp {
        [JsonProperty("key")]
        public char RecStatus { get; set; }
        [JsonProperty("total")]
        public int Total { get; set; }
    }
}