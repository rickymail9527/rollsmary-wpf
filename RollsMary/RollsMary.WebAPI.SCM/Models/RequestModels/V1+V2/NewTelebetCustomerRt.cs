using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class NewTelebetCustomerRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string pCustCName { get; set; }

        [JsonProperty(PropertyName = "custEName")]
        public string pCustEName { get; set; }

        [JsonProperty(PropertyName = "custNickName")]
        public string pCustNickName { get; set; }

        [JsonProperty(PropertyName = "telbCashType")]
        public string pTelbCashType { get; set; }

        [JsonProperty(PropertyName = "custTelSMS")]
        public string pCustTelSms { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "smsLangCD")]
        public string pSMSLangCd { get; set; }

        [JsonProperty(PropertyName = "telbNotifyAgent")]
        public string pTelbNotifyAgent { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "custRemark")]
        public string pCustRemark { get; set; }

        [JsonProperty(PropertyName = "telbBPlayRatio")]
        public int pTelbBPlayRatio { get; set; }

        //[JsonProperty(PropertyName = "is_telb_premium_acc")]
        //public char pIsTelbPremiumAcc { get; set; }
    }
}