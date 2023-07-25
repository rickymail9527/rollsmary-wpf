using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class TelebetPremiumAssignPointRt {
        [JsonProperty(PropertyName = "admissionIdFrom")]
        public long pAdmissionIDFrom { get; set; }

        [JsonProperty(PropertyName = "admissionIdTo")]
        public long pAdmissionIDTo { get; set; }

        [JsonProperty(PropertyName = "customerRidTo")]
        public long pCustomerRIDTo { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "custCurTableBalFrom")]
        public decimal pCustCurTableBalFrom { get; set; }

        [JsonProperty(PropertyName = "custCurTableBalTo")]
        public decimal pCustCurTableBalTo { get; set; }

        [JsonProperty(PropertyName = "fundInOutRowId")]
        public long pRefRID { get; set; }

        //2023-07-25 Osborn add, 雙錢包的遊戲類型
        [JsonProperty(PropertyName ="gameTypeCd")]
        public string pGameType { get; set; }
    }
}
