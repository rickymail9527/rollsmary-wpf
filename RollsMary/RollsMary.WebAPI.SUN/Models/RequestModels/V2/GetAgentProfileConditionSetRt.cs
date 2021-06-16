using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///18.3.1 Get Agent Profile Condition Set  下線戶口條件設定
    /// </summary>
    public class GetAgentProfileConditionSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}