using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetApiAccessTokenRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

    }

    public class SetApiAccessTokenRp {
        [JsonProperty(PropertyName = "token")]
        public string token { get; set; }

    }

}