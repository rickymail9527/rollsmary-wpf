using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class TelebetAssignPointRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRID { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal pRatio { get; set; }

        //[JsonProperty(PropertyName = "amount")]
        //public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "amountCash")]
        public decimal pAmountCash { get; set; }

        [JsonProperty(PropertyName = "amountMarker")]
        public decimal pAmountMarker { get; set; }

        [JsonProperty(PropertyName = "fundInOutRowId")]
        public long pRefRID { get; set; }

        //2023-07-25 Osborn add, 雙錢包的遊戲類型
        [JsonProperty(PropertyName ="gameTypeCd")]
        public string pGameType { get; set; }
    }
}
