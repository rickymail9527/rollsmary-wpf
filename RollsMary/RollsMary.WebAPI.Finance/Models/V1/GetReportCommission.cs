using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReportCommissionRt {
        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "period")]
        public string pPeriod { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }
    }
}