using Newtonsoft.Json;

namespace RollsMary.Share.Models {

    public class Ipad3Bo_PostAgentCardActionModel : Ipad3BoModel {

        [JsonProperty(PropertyName = "action")]
        public string pAction { get; set; }

        [JsonProperty(PropertyName = "agent_type_AP")]
        public string pAgentType_AP { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal wAmount { get; set; }


    }
}