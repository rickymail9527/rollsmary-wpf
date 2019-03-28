using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class GetTelebet_Agent_WalletBalRp : LegacyResponseBaseModel {
        private GetTelebetAgentWalletBalDataModel _wData = new GetTelebetAgentWalletBalDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetTelebetAgentWalletBalDataModel wData { get { return _wData; } set { _wData = value; } }

        public GetTelebet_Agent_WalletBalRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class GetTelebet_Agent_WalletBal_CashChipList_Model {
        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "CurrencyCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "Ratio")]
        public decimal wRatio { get; set; }

        [JsonProperty(PropertyName = "StoreCashChip")]
        public decimal wStoreCashChip { get; set; }
    }

    public class GetTelebetAgentWalletBalDataModel {
        private List<GetTelebet_Agent_WalletBal_CashChipList_Model> _wData = new List<GetTelebet_Agent_WalletBal_CashChipList_Model>();
        [JsonProperty(PropertyName = "StoreCashChipList")]
        public List<GetTelebet_Agent_WalletBal_CashChipList_Model> wStoreCashChipList { get { return _wData; } set { _wData = value; } }
    }
}
