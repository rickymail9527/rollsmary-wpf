using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public abstract class SetCreditControlAssetBase {
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}