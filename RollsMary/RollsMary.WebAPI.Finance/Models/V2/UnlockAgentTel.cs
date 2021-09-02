using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class UnlockAgentTelRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "processID")]
        public string pProcessID { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }

    public class UnlockAgentTelRp {
    }
}