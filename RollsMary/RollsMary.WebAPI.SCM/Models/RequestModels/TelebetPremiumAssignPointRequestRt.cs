using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class TelebetPremiumAssignPointRequestRt {
        [JsonProperty(PropertyName = "fmSessionID")]
        public long pFmSessionID { get; set; }

        [JsonProperty(PropertyName = "fmAgentCodeIn")]
        public string pFmAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "fmCustomerRid")]
        public long pFmCustomerRid { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal pRatio { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "amount_C")]
        public decimal pAmount_C { get; set; }

        [JsonProperty(PropertyName = "amount_S")]
        public decimal pAmount_S { get; set; }

        [JsonProperty(PropertyName = "amount_I")]
        public decimal pAmount_I { get; set; }

        [JsonProperty(PropertyName = "amount_CI")]
        public decimal pAmount_CI { get; set; }

        [JsonProperty(PropertyName = "amount_MI")]
        public decimal pAmount_MI { get; set; }

        [JsonProperty(PropertyName = "toSessionID")]
        public long pToSessionID { get; set; }

        [JsonProperty(PropertyName = "toCustomerRid")]
        public long pToCustomerRid { get; set; }

        [JsonProperty(PropertyName = "fundOutRid")]
        public long pFundOutRid { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_HKD")]
        public decimal pAgentTotCustCurTableBal_HKD { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_CNY")]
        public decimal pAgentTotCustCurTableBal_CNY { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_PHP")]
        public decimal pAgentTotCustCurTableBal_PHP { get; set; }

        [JsonProperty(PropertyName = "custCurTableBal")]
        public decimal pCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "withdrawal_Win")]
        public decimal pWithdrawal_Win { get; set; }

        [JsonProperty(PropertyName = "withdrawal_Capital")]
        public decimal pWithdrawal_Capital { get; set; }
    }
}