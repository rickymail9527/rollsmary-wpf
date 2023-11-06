using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetAgentStoreCashChipRt : BaseRt {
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
