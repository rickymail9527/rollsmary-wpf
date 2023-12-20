using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class NewTelebetCustomerRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string pCustCName { get; set; }

        [JsonProperty(PropertyName = "custTelSMS")]
        public string pCustTelSms { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "smsLangCd")]
        public string pSMSLangCd { get; set; }

        [JsonProperty(PropertyName = "telbNotifyAgent")]
        public string pTelbNotifyAgent { get; set; }

        [JsonProperty(PropertyName = "telbCreditType")]
        public string pTelbCreditType { get; set; }

        [JsonProperty(PropertyName = "platform")]
        public string pPlatform { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public int pRatio { get; set; }

        [JsonProperty(PropertyName = "isTelbPremiumAcc")]
        public char pIsTelbPremiumAcc { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "custRemark")]
        public string pCustRemark { get; set; }
    }
}
