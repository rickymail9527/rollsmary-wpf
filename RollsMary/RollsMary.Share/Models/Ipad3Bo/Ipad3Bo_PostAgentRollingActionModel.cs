using Newtonsoft.Json;

namespace RollsMary.Share.Models {

    public class Ipad3Bo_PostAgentRollingActionModel : Ipad3BoModel {


        [JsonProperty(PropertyName = "agent_type_AP")]
        public string pAgentType_AP { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "rolling_amount")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "total_rolling_amount")]
        public decimal wTtlRolling { get; set; }

    }
}