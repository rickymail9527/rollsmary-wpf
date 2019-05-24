using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///  3. Get Agent Profile DefaultSet 下線預設條件
    /// </summary>
    public class GetAgentProfileDefaultSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}