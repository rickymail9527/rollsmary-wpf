using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public class GetCreditApplicationListItemRp : GetCreditApplicationBaseRp {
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