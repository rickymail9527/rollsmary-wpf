using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppSetSMSIVRInputRt {
        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }
    public class FinAppSetSMSIVRInputRtRp {
        [JsonProperty(PropertyName = "data")]
        public string Data { get; set; }


    }
}