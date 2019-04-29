using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 12. Get Agent Profile Cust List  取得客人名單
    /// </summary>
    public class GetAgentProfileCustListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

    }
}