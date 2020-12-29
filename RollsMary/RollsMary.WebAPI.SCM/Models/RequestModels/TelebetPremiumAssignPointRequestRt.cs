using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class TelebetPremiumAssignPointRequestRt {

        [JsonProperty(PropertyName = "fmSessionID")]
        public long wFmSessionID { get; set; }

        [JsonProperty(PropertyName = "fmAgentCodeIn")]
        public string wFmAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "fmCustomerRid")]
        public long wFmCustomerRid { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal wRatio { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "amount_C")]
        public decimal wAmount_C { get; set; }

        [JsonProperty(PropertyName = "amount_S")]
        public decimal wAmount_S { get; set; }

        [JsonProperty(PropertyName = "amount_I")]
        public decimal wAmount_I { get; set; }

        [JsonProperty(PropertyName = "amount_CI")]
        public decimal wAmount_CI { get; set; }

        [JsonProperty(PropertyName = "amount_MI")]
        public decimal wAmount_MI { get; set; }

        [JsonProperty(PropertyName = "toSessionID")]
        public long wToSessionID { get; set; }

        [JsonProperty(PropertyName = "toCustomerRid")]
        public long wToCustomerRid { get; set; }

        [JsonProperty(PropertyName = "fundInRid")]
        public long wFundInRid { get; set; }

        [JsonProperty(PropertyName = "fmCustCurTableBal")]
        public decimal wFmCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_HKD")]
        public decimal wAgentTotCustCurTableBal_HKD { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_CNY")]
        public decimal wAgentTotCustCurTableBal_CNY { get; set; }

        [JsonProperty(PropertyName = "agentTotCustCurTableBal_PHP")]
        public decimal wAgentTotCustCurTableBal_PHP { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<TelebetPremiumAssignPointDataModel> pDataList { get; set; }
    }


    public class TelebetPremiumAssignPointDataModel {
        [JsonProperty(PropertyName = "zoneCD")]
        public string wZoneCD { get; set; }

        [JsonProperty(PropertyName = "fundOutRid")]
        public long wFundOutRid { get; set; }

        [JsonProperty(PropertyName = "withdrawal_Capital")]
        public decimal wWithdrawal_Capital { get; set; }

        [JsonProperty(PropertyName = "withdrawal_Win")]
        public decimal wWithdrawal_Win { get; set; }

    }
}