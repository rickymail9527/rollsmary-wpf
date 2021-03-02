using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GetTelebetWalletBalRp {
        private List<GetTelebetWalletBalDataModel> _WalletList = new List<GetTelebetWalletBalDataModel>();
        [JsonProperty(PropertyName = "walletList")]
        public List<GetTelebetWalletBalDataModel> WalletList { get { return _WalletList; } set { _WalletList = value; } }

    }

    public class GetTelebetWalletBalDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal Ratio { get; set; }

        [JsonProperty(PropertyName = "walletAmt")]
        public decimal WalletAmount { get; set; }
    }
}
