using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.2 Get Agent Profile SelfConditionSet    下線獨立戶口設置 （本戶口設定）
    /// </summary>
    public class GetAgentProfileSelfConditionSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

    }
}