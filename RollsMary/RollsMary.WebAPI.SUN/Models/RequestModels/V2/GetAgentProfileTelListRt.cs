using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 16. Get Auth Agent Tel List  授權人電話號碼
    /// </summary>
    public class GetAgentProfileTelListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}