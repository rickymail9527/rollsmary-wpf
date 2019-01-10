using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class TelebetFundOutRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "fundInOutRowId")]
        public long pRefRID { get; set; }

        [JsonProperty(PropertyName = "custCurTableBal")]
        public decimal pCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "fundOutAmt")]
        public decimal pFundOutAmt { get; set; }
    }
}