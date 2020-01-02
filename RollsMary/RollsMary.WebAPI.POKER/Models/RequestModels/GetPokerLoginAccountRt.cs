using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerLoginAccountRt : ResponseBaseModel {
        [JsonProperty(PropertyName = "password")]
        public string Password { get; set; }

        [JsonProperty(PropertyName = "opt")]
        public string OPT { get; set; }

        [JsonProperty(PropertyName = "captcha")]
        public string Captcha { get; set; }

        [JsonProperty(PropertyName = "active_device")]
        public bool ActiveDevice { get; set; }
    }
}
