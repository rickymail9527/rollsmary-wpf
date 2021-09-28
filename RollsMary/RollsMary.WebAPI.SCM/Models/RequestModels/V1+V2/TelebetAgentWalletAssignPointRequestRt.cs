using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class TelebetAgentWalletAssignPointRequestRt {
        [JsonProperty(PropertyName = "sessionID")]
        public long pSessionID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRid { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal pRatio { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "fundInRid")]
        public long pFundInRid { get; set; }

        [JsonProperty(PropertyName = "custCurTableBal")]
        public decimal pCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_HKD")]
        public decimal pAgentTotCustCurTableBal_HKD { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_CNY")]
        public decimal pAgentTotCustCurTableBal_CNY { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_PHP")]
        public decimal pAgentTotCustCurTableBal_PHP { get; set; }
    }
}