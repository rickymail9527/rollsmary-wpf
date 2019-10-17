using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN {
    public class GetGroupContact_ByAgentCodeInRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("compNo")]
        public int CompNo { get; set; }

    }
}