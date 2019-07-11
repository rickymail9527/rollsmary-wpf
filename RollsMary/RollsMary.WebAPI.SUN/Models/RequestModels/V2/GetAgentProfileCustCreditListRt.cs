using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 10. Get Agent Profile Cust Credit List 獨立客人批額列表
    /// </summary>
    public class GetAgentProfileCustCreditListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

    }
}