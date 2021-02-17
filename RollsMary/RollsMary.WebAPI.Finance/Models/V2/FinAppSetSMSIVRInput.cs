using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppSetSMSIVRInputRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }
    }
    public class FinAppSetSMSIVRInputRtRp {
        [JsonProperty(PropertyName = "data")]
        public string Data { get; set; }
    }
}