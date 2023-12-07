using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class EditCustWinLossRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRID { get; set; }

        [JsonProperty(PropertyName = "CurrCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "custWinLossAmt")]
        public decimal pCustWinLossAmt { get; set; }

        [JsonProperty(PropertyName = "refRid")]
        public int pRefRid { get; set; }
    }
}