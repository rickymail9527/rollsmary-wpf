using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.4.4  Get Agent Profile CommSet CurrCode List   佣金設定-按貨幣
    /// </summary>
    public class GetAgentProfileCommSetCurrCodeListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }
    }
}