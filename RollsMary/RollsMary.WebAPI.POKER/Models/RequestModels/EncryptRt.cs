using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class EncryptRt {
        [JsonProperty(PropertyName = "encrypt_ivr")]
        public string EncryptIVR { get; set; }
    }
}