using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class EditCustPointRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRID { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "custPointAmt")]
        public decimal pCustPointAmt { get; set; }

        [JsonProperty(PropertyName = "refRid")]
        public int pRefRid { get; set; }
    }
}