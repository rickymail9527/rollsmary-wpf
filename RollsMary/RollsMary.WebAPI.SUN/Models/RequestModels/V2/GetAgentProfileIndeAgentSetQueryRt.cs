using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.3 Get Agent Profile IndeAgentSet Query   下線獨立戶口設置 （下線戶口查詢）
    /// </summary>
    public class GetAgentProfileIndeAgentSetQueryRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}