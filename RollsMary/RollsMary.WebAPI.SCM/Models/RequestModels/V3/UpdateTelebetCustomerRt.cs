using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class UpdateTelebetCustomerRt {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string pCustCName { get; set; }

        [JsonProperty(PropertyName = "custTelSMS")]
        public string pCustTelSms { get; set; }

        [JsonProperty(PropertyName = "smsLangCd")]
        public string pSMSLangCd { get; set; }

        [JsonProperty(PropertyName = "telbNotifyAgent")]
        public string pTelbNotifyAgent { get; set; }

        [JsonProperty(PropertyName = "telbCreditType")]
        public string pTelbCreditType { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char pStatus { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal pRatio { get; set; }

        [JsonProperty(PropertyName = "isTelbPremiumAcc")]
        public char pIsTelbPremiumAcc { get; set; }

        [JsonProperty(PropertyName = "custRemark")]
        public string pCustRemark { get; set; }
    }
}