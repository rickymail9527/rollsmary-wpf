using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSummaryTotalInHKDRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAgentSummaryTotalInHKDRp {
        [JsonProperty(PropertyName = "totIOUHKD")]
        public decimal TotalIOUHKD { get; set; }

        [JsonProperty(PropertyName = "totStoreCashChipHKD")]
        public decimal TotalStoreCashChipHKD { get; set; }
    }
}