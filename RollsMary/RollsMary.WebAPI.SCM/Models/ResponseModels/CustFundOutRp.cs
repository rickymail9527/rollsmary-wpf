using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class CustFundOutRp : WebApiRpMsg {

        private CustFundOutDataModel _wData = new CustFundOutDataModel();
        [JsonProperty(PropertyName = "data")]
        public CustFundOutDataModel wData { get { return _wData; } set { _wData = value; } }

        public CustFundOutRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class CustFundOutDataModel {
        [JsonProperty(PropertyName = "fxRate")]
        public decimal wFxRate { get; set; }

        [JsonProperty(PropertyName = "fxRateDiv")]
        public decimal wFxRateDiv { get; set; }

    }
}