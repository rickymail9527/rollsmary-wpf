using Newtonsoft.Json;

namespace RollsMary.WebAPI.YEALINK.Models {
    public class SetAppSIPModel {
        [JsonProperty(PropertyName = "data")]
        public AppSIPModel wData { get; set; }
    }

    public class AppSIPModel {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dial_code")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "app_code")]
        public string wAppCode { get; set; }

        [JsonProperty(PropertyName = "sip_number")]
        public string wSIPNumber { get; set; }
    }
}