using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.1 Get Agent Profile ConditionSet List  下線獨立戶口設置  
    /// </summary>
    public class GetAgentProfileConditionSetListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}