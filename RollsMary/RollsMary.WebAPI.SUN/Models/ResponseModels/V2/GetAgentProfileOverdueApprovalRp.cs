using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 8. Get Agent Profile Overdue Approval 下線過期貸款批示
    /// </summary>
    public class GetAgentProfileOverdueApprovalRp : ResponseBaseModel {

        private GetAgentProfileOverdueApprovalDataModel _data = new GetAgentProfileOverdueApprovalDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileOverdueApprovalDataModel Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileOverdueApprovalDataModel {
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