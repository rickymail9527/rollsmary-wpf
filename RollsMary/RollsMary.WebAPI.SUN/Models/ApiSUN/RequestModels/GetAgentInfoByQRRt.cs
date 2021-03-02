using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class GetAgentInfoByQRRt {
        [JsonProperty("qr_string")]
        public string wQRString { get; set; }
    }
}