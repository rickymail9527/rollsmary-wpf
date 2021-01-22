using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GetTelebetCreditTranRp {
        [JsonProperty(PropertyName = "totRecCount")]
        public long TotRecCount { get; set; }

        [JsonProperty(PropertyName = "totCustWinLossAmt")]
        public decimal TotCustWinLossAmt { get; set; }

        [JsonProperty(PropertyName = "totAgentWinLossAmt")]
        public decimal TotAgentWinLossAmt { get; set; }

        private List<GetTelebetCreditTranData> _Lst = new List<GetTelebetCreditTranData>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GetTelebetCreditTranData> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetTelebetCreditTranData {
        [JsonProperty(PropertyName = "telbCreditType")]
        public string TelbCreditType { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string ActionType { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "creditAmt")]
        public decimal CreditAmt { get; set; }

        [JsonProperty(PropertyName = "creditAmtBal")]
        public decimal CreditAmtBal { get; set; }

        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "tranRid")]
        public long TranRID { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "lastUpdate")]
        public DateTime LastUpdate { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal Ratio { get; set; }

        [JsonProperty(PropertyName = "agentWinLossAmt")]
        public decimal AgentWinLossAmt { get; set; }
    }
}