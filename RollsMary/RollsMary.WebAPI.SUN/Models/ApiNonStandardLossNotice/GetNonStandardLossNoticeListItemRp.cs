using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    public class GetNonStandardLossNoticeListItemRp : GetNonStandardLossNoticeBaseRp {
        [JsonProperty("recTypeName")]
        public string RecTypeName { get; set; }
        [JsonProperty("recStatusName")]
        public string RecStatusName { get; set; }
        [JsonProperty("agentAccountType")]
        public string AgentAccountType { get; set; }
        [JsonProperty("agentAccountTypeLabel")]
        public List<GetNonStandardLossNoticeListItemAgentLabel> AgentAccountTypeLabel { get; set; }
        [JsonProperty("agentType")]
        public string AgentType { get; set; }
        [JsonProperty("agentTypeLabel")]
        public List<GetNonStandardLossNoticeListItemAgentLabel> AgentTypeLabel { get; set; }
    }
}