using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class GetTelebetWalletTranRp {
        private List<TelebetWalletTranData> _Lst = new List<TelebetWalletTranData>();
        [JsonProperty(PropertyName = "totRecCount")]
        public int TotRecCount { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<TelebetWalletTranData> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class TelebetWalletTranData {
        [JsonProperty(PropertyName = "crtTimestamp")]
        public System.DateTime CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string ActionType { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal Ratio { get; set; }

        [JsonProperty(PropertyName = "tranAmt")]
        public decimal Amount { get; set; }

        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "capitalAmt")]
        public decimal CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "withdrawalAmt")]
        public decimal WithdrawalAmt { get; set; }

        [JsonProperty(PropertyName = "telbWinLossAmt")]
        public decimal WinLoss { get; set; }

        [JsonProperty(PropertyName = "checkoutAmt")]
        public decimal PlayExitAmt { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "updByCName")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName ="gameTypeCd")]
        public string GameType { get; set; }

    }
}
