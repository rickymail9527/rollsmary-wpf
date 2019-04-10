using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 8. Get Agent Profile Overdue Approval 下線過期貸款批示
    /// </summary>
    public class GetAgentProfileOverdueApprovalRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

    }
}