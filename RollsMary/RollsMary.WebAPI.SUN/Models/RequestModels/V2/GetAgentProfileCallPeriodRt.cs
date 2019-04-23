using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 14. Get Agent Profile Call Period 接收電話時段
    /// </summary>
    public class GetAgentProfileCallPeriodRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}