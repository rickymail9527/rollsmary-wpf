using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public abstract class SetCreditControlBase {
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}