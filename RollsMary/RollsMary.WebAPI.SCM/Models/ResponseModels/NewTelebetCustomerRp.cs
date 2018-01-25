using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class NewTelebetCustomerRp : WebApiRpMsg {

        private NewTelebetCustomerDataModel _wData = new NewTelebetCustomerDataModel();
        [JsonProperty(PropertyName = "data")]
        public NewTelebetCustomerDataModel wData { get { return _wData; } set { _wData = value; } }

        public NewTelebetCustomerRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class NewTelebetCustomerDataModel {
        [JsonProperty(PropertyName = "customerRid")]
        public long wCustomerRid { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string wTelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string wTelbCustomerNumID { get; set; }

    }
}