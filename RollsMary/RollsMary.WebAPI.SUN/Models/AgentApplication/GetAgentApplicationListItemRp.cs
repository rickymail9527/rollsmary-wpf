using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    public class GetAgentApplicationListItemRp : GetAgentApplicationBaseRp {
        [JsonProperty("subRecType")]
        public string SubRecType { get; set; }
        [JsonProperty("agentAccountType")]
        public string AgentAccountType { get; set; }
        [JsonProperty("agentAccountTypeLabel")]
        public List<GetAgentApplicationListItemAgentLabel> AgentAccountTypeLabel { get; set; }
        [JsonProperty("agentType")]
        public string AgentType { get; set; }
        [JsonProperty("agentTypeLabel")]
        public List<GetAgentApplicationListItemAgentLabel> AgentTypeLabel { get; set; }
    }
}