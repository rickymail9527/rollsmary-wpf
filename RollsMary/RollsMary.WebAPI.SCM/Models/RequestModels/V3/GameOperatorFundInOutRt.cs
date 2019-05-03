using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GameOperatorFundInOutRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "tranRid")]
        public long pTranRID { get; set; }

        [JsonProperty(PropertyName = "companyCode")]
        public string pCompanyCode { get; set; }

        [JsonProperty(PropertyName = "gameOpUserId")]
        public string pGameOpUserId { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }
    }
}