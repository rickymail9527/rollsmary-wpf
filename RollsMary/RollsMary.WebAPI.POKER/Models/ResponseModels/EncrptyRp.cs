using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class EncryptRp {
        [JsonProperty(PropertyName = "dencrypt")]
        public string Dencrypt { get; set; }
    }
}