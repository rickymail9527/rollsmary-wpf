using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GameOperatorLoginRt {
        [JsonProperty(PropertyName = "companyCode")]
        public string pCompanyCode { get; set; }

        [JsonProperty(PropertyName = "userId")]
        public string pUserId { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string pUserName { get; set; }

        [JsonProperty(PropertyName = "custTelSMS")]
        public string pCustTelSMS { get; set; }

        [JsonProperty(PropertyName = "admissionId")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "tranRid")]
        public long pTranRID { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }
}