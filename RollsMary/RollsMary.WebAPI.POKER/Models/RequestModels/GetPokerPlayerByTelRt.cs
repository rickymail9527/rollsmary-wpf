using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerPlayerByTelRt {
        [JsonProperty(PropertyName = "tel_code")]
        public string TelCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "captcha")]
        public string Captcha { get; set; }

        [JsonProperty(PropertyName = "source")]
        public int Source { get; set; }
    }
}
