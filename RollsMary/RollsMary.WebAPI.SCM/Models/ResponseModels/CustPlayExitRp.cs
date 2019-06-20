using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class CustPlayExitRp : LegacyResponseBaseModel {

        private CustPlayExitDataModel _wData = new CustPlayExitDataModel();
        [JsonProperty(PropertyName = "data")]
        public CustPlayExitDataModel wData { get { return _wData; } set { _wData = value; } }

        public CustPlayExitRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class CustPlayExitDataModel {
        [JsonProperty(PropertyName = "fxRate")]
        public decimal wFxRate { get; set; }

        [JsonProperty(PropertyName = "fxRateDiv")]
        public decimal wFxRateDiv { get; set; }

    }
}