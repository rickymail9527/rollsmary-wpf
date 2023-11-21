using Newtonsoft.Json;
namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppCheckIVRPwdRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }
    }
    public class FinAppCheckIVRPwdRp {
        [JsonProperty(PropertyName = "data")]
        public string Data { get; set; }
    }
}