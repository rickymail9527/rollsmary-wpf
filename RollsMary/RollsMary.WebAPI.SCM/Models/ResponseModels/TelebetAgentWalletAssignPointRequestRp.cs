using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class TelebetAgentWalletAssignPointRequestRp : LegacyResponseBaseModel {
        private TelebetAgentWalletAssignPointRequestDataModel _wData = new TelebetAgentWalletAssignPointRequestDataModel();
        [JsonProperty(PropertyName = "data")]
        public TelebetAgentWalletAssignPointRequestDataModel wData { get { return _wData; } set { _wData = value; } }

        //private List<SetTelebetAgentAssignPointResult> _wData = new List<SetTelebetAgentAssignPointResult>();
        //[JsonProperty(PropertyName = "data")]
        //public List<SetTelebetAgentAssignPointResult> wData { get { return _wData; } set { _wData = value; } }

        public TelebetAgentWalletAssignPointRequestRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }

    }

    public class TelebetAgentWalletAssignPointRequestDataModel {
        [JsonProperty(PropertyName = "zoneCd")]
        public string wZoneCD;
        [JsonProperty(PropertyName = "chipCd")]
        public string wChipCode;
        [JsonProperty(PropertyName = "rollexFundIOLongRowId")]
        public long wTelebetTranDtlRowID;
        [JsonProperty(PropertyName = "openBal_C")]
        public decimal wAmount_C;
        [JsonProperty(PropertyName = "openBal_S")]
        public decimal wAmount_S;
        [JsonProperty(PropertyName = "openBal_I")]
        public decimal wAmount_I;
        [JsonProperty(PropertyName = "openBal_CI")]
        public decimal wAmount_CI;
        [JsonProperty(PropertyName = "openBal_MI")]
        public decimal wAmount_MI;
    }
}