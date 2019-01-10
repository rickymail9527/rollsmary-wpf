using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class TelebetPremiumAssignPointRt {
        [JsonProperty(PropertyName = "admissionIdFrom")]
        public long pAdmissionIDFrom { get; set; }

        [JsonProperty(PropertyName = "admissionIdTo")]
        public long pAdmissionIDTo { get; set; }

        [JsonProperty(PropertyName = "customerRidTo")]
        public long pCustomerRIDTo { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "custCurTableBal")]
        public decimal pCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "fundInOutRowId")]
        public long pRefRID { get; set; }
    }
}