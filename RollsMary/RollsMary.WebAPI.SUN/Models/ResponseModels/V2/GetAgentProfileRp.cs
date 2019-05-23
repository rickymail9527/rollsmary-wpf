using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 1.Get Agent Profile 個人化設定
    /// </summary>
    public class GetAgentProfileRp : ResponseBaseModel {
        private GetAgentProfileDataModel _data = new GetAgentProfileDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileDataModel Data { get { return _data; } set { _data = value; } }
    }

    public class GetAgentProfileDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custCreditCount")]
        public int CustCreditCount { get; set; }

        [JsonProperty(PropertyName = "notifyBeforeDueDate")]
        public int NotifyBeforeDueDate { get; set; }

        [JsonProperty(PropertyName = "enableOverdueApproval")]
        public string EnableOverdueApproval { get; set; }

        [JsonProperty(PropertyName = "callPeriodCount")]
        public int CallPeriodCount { get; set; }
    }
}