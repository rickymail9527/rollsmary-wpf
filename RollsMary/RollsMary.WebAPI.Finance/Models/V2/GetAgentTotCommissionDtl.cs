using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentTotCommissionDtlRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAgentTotCommissionDtlRp {
        [JsonProperty(PropertyName = "totPrevMthCommHKD")]
        public decimal TotalPrevMthCommHKD { get; set; }

        [JsonProperty(PropertyName = "totCurMthCommHKD")]
        public decimal TotalCurMthCommHKD { get; set; }
    }
}