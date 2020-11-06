using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.4.2 Get Agent Profile CommSet Location List    佣金設定-地区
    /// </summary>
    public class GetAgentProfileCommSetLocationListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }
    }
}