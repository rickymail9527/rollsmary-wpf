using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public class GetAgentLatestCreditApplicationResultRp : GetAgentLatestCreditApplicationBaseRp {
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
        [JsonProperty("examinedReason")]
        public string ExaminedReason { get; set; }
        [JsonProperty("examinedDt")]
        public System.Nullable<System.DateTime> ExaminedDt { get; set; }
        [JsonProperty("examinedBy")]
        public System.Nullable<long> ExaminedBy { get; set; }
        [JsonProperty("examinerName")]
        public string ExaminerName { get; set; }
        [JsonProperty("updDt")]
        public System.Nullable<System.DateTime> UpdDt { get; set; }
        [JsonProperty("updBy")]
        public System.Nullable<long> UpdBy { get; set; }
        [JsonProperty("updByName")]
        public string UpdByName { get; set; }
        [JsonProperty("dtl")]
        public List<GetCreditApplicationDtlResultRp> Dtl { get; set; }
    }
}