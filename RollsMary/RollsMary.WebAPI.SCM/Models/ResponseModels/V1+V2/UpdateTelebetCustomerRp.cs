using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class UpdateTelebetCustomerRp : LegacyResponseBaseModel {

        private UpdateTelebetCustomerDataModel _wData = new UpdateTelebetCustomerDataModel();
        [JsonProperty(PropertyName = "data")]
        public UpdateTelebetCustomerDataModel wData { get { return _wData; } set { _wData = value; } }

        public UpdateTelebetCustomerRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class UpdateTelebetCustomerDataModel {
        [JsonProperty(PropertyName = "customerRid")]
        public long wCustomerRid { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string wTelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string wTelbCustomerNumID { get; set; }
    }
}