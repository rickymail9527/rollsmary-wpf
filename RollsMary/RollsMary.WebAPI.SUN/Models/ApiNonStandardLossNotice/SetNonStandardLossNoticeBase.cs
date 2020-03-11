using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    public abstract class SetNonStandardLossNoticeBase {
        [JsonProperty("executedBy")]
        public long ExecutedBy { get; set; }
    }
}