using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GetAgentDetailsRp {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentName { get; set; }

        [JsonProperty(PropertyName = "nationality")]
        public string Nationality { get; set; }
    }
}
