using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 11. Get Agent Profile Cust Credit  獨立客人批額
    /// </summary>
    public class GetAgentProfileCustCreditRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRID")]
        public long CustomerRID { get; set; }
    }
}