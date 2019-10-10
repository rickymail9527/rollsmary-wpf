using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class EditCustV2RequestPointRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRID { get; set; }

        [JsonProperty(PropertyName = "CurrCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "custV2RequestPointAmt")]
        public decimal pCustV2RequestPointAmt { get; set; }

        [JsonProperty(PropertyName = "refRid")]
        public int pRefRid { get; set; }
    }
}