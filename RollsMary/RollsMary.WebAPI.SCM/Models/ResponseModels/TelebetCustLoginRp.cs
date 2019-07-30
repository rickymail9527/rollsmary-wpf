using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {

    public class TelebetCustLoginRp : LegacyResponseBaseModel {

        private TelebetCustLoginDataModel _wData = new TelebetCustLoginDataModel();
        [JsonProperty(PropertyName = "data")]
        public TelebetCustLoginDataModel wData { get { return _wData; } set { _wData = value; } }

        public TelebetCustLoginRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class TelebetCustLoginDataModel {
        private TelebetCustLoginInfoModel _wCustLoginInfoResult = new TelebetCustLoginInfoModel();
        [JsonProperty(PropertyName = "custLoginInfo")]
        public TelebetCustLoginInfoModel wCustLoginInfoResult { get { return _wCustLoginInfoResult; } set { _wCustLoginInfoResult = value; } }
    }

    public class TelebetCustLoginInfoModel {
        [JsonProperty(PropertyName = "loginType")]
        public string wLoginType { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custId")]
        public string wTelbCustomerId { get; set; }

        [JsonProperty(PropertyName = "customerIntRid")]
        public long wCustomerRid { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumID")]
        public string wTelbCustomerNumId { get; set; }

        [JsonProperty(PropertyName = "telbShadowLoginID")]
        public string wTelbShadowLoginId { get; set; }

        [JsonProperty(PropertyName = "custName")]
        public string wCustName { get; set; }

        [JsonProperty(PropertyName = "credit")]
        public decimal wCredit { get; set; }

        [JsonProperty(PropertyName = "availCredit")]
        public decimal wAvailCredit { get; set; }

        [JsonProperty(PropertyName = "telList")]
        public string wTelbSms { get; set; }

        [JsonProperty(PropertyName = "sessionId")]
        public long wSessionID { get; set; }

        [JsonProperty(PropertyName = "rolltranId")]
        public long wRollTranID { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wTelbCurrCode { get; set; }

        [JsonProperty(PropertyName = "isfirstLogin")]
        public char wIsFirstLogin { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long wUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerID")]
        public string wUpLvlCustomerID { get; set; }
    }
}