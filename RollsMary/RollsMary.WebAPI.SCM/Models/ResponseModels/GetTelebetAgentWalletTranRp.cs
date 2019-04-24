using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class GetTelebetAgentWalletTranRp : LegacyResponseBaseModel {
        private GetTelebetAgentWalletTranDataModel _wData = new GetTelebetAgentWalletTranDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetTelebetAgentWalletTranDataModel wData { get { return _wData; } set { _wData = value; } }

        public GetTelebetAgentWalletTranRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }

    }

    public class GetTelebetAgentWalletTranDataModel {
        [JsonProperty(PropertyName = "recordCount")]
        public int wRecordCount { get; set; }
        private List<GetTelebetAgentWalletTranListModel> _wData = new List<GetTelebetAgentWalletTranListModel>();
        [JsonProperty(PropertyName = "TelebetAgentWalletTranList")]
        public List<GetTelebetAgentWalletTranListModel> wTelebetAgentWalletTranList { get { return _wData; } set { _wData = value; } }
    }

    public class GetTelebetAgentWalletTranListModel {
        [JsonProperty(PropertyName = "curDateTime")]
        public System.DateTime wCurDateTime { get; set; }
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }
        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }
        [JsonProperty(PropertyName = "actionType")]
        public string wActionType { get; set; }
        [JsonProperty(PropertyName = "tranType")]
        public string wTranType { get; set; }
        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }
        [JsonProperty(PropertyName = "ratio")]
        public decimal wRatio { get; set; }
        [JsonProperty(PropertyName = "amount")]
        public System.Nullable<decimal> wAmount { get; set; }
        [JsonProperty(PropertyName = "sessionID")]
        public System.Nullable<long> wSessionID { get; set; }
        [JsonProperty(PropertyName = "telbCustomerID")]
        public string wTelbCustomerID { get; set; }
        [JsonProperty(PropertyName = "capitalAmt")]
        public System.Nullable<decimal> wCapitalAmt { get; set; }
        [JsonProperty(PropertyName = "withdrawalAmt")]
        public System.Nullable<decimal> wWithdrawalAmt { get; set; }
        [JsonProperty(PropertyName = "winLoss")]
        public System.Nullable<decimal> wWinLoss { get; set; }
        [JsonProperty(PropertyName = "playExitAmt")]
        public System.Nullable<decimal> wPlayExitAmt { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
        [JsonProperty(PropertyName = "updByCName")]
        public string wUpdByCName { get; set; }

    }
}