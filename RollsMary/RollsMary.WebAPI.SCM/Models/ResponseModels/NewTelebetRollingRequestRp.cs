using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class NewTelebetRollingRequestRp : LegacyResponseBaseModel {

        private NewTelebetRollingRequestDataModel _wData = new NewTelebetRollingRequestDataModel();
        [JsonProperty(PropertyName = "data")]
        public NewTelebetRollingRequestDataModel wData { get { return _wData; } set { _wData = value; } }

        public NewTelebetRollingRequestRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }

    }

    public class NewTelebetRollingRequestDataModel {
        //[JsonProperty(PropertyName = "tranNo")]
        //public long wTranNo { get; set; }

        //[JsonProperty(PropertyName = "customerRid")]
        //public long wCustomerRid { get; set; }

        //[JsonProperty(PropertyName = "rollTranRid")]
        //public long wRollTranRid { get; set; }
    }
}