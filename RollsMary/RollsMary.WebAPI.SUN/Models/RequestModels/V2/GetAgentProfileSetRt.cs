using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 6. Get Agent Profile Set 下線戶口設定
    /// </summary>
    public class GetAgentProfileSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}