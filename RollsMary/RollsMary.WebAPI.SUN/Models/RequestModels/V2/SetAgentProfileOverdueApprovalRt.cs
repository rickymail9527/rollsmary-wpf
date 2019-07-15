using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 9. Set Agent Profile Overdue Approval 下線過期借款批示
    /// </summary>
    public class SetAgentProfileOverdueApprovalRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "enableOverdueApproval")]
        public string EnableOverdueApproval { get; set; }

        [JsonProperty(PropertyName = "conditionOverdueDay")]
        public int ConditionOverdueDay { get; set; }

        [JsonProperty(PropertyName = "conditionOverAmout")]
        public decimal ConditionOverAmout { get; set; }

        [JsonProperty(PropertyName = "approveRolling")]
        public string ApproveRolling { get; set; }

        [JsonProperty(PropertyName = "approveWithdrawal")]
        public string ApproveWithdrawal { get; set; }

    }
}