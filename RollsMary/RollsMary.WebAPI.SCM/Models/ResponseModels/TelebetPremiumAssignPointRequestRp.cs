using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class TelebetPremiumAssignPointRequestRp : LegacyResponseBaseModel {
        private TelebetPremiumAssignPointRequestDataModel _wData = new TelebetPremiumAssignPointRequestDataModel();
        [JsonProperty(PropertyName = "data")]
        public TelebetPremiumAssignPointRequestDataModel wData { get { return _wData; } set { _wData = value; } }

        public TelebetPremiumAssignPointRequestRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }

    }

    public class TelebetPremiumAssignPointRequestDataModel {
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