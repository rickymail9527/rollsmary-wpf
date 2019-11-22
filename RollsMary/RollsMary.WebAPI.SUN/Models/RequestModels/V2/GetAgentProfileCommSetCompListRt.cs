using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.4.3 Get Agent Profile CommSet Comp List   佣金設定-公司(按地區列表該地區所有公司)
    /// </summary>
    public class GetAgentProfileCommSetCompListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }
    }
}