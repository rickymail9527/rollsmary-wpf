using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class UpdateTelebetCustomerRt {
        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRid { get; set; }

        [JsonProperty(PropertyName = "custTelSMS")]
        public string pCustTelSms { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string pCustCName { get; set; }

        [JsonProperty(PropertyName = "custEName")]
        public string pCustEName { get; set; }

        [JsonProperty(PropertyName = "custNickName")]
        public string pCustNickName { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char pStatus { get; set; }

        [JsonProperty(PropertyName = "smsLangCD")]
        public string pSMSLangCd { get; set; }

        [JsonProperty(PropertyName = "telbNotifyAgent")]
        public string pTelbNotifyAgent { get; set; }

        [JsonProperty(PropertyName = "telbBPlayRatio")]
        public decimal pTelbBPlayRatio { get; set; }

        [JsonProperty(PropertyName = "telbCashType")]
        public string pTelbCashType { get; set; }

        [JsonProperty(PropertyName = "custRemark")]
        public string pCustRemark { get; set; }

        [JsonProperty(PropertyName = "isTelbPremiumAcc")]
        public char pIsTelbPremiumAcc { get; set; }
    }
}