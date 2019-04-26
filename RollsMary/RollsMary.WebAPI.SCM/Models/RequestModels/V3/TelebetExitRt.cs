using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class TelebetExitRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "fundInOutRowId")]
        public long pRefRID { get; set; }

        // 客人枱面數
        [JsonProperty(PropertyName = "custCurTableBal")]
        public decimal pCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "tableNo")]
        public string pTableNo { get; set; }
    }
}