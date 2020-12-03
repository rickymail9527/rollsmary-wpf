using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {

    public class GetAgentStoreCashChipRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }

    public class GetAgentStoreCashChipRp {
        [JsonProperty(PropertyName = "storeCashChipHKD")]
        public decimal StoreCashChipHKD { get; set; }
    }
}
