using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    public class GetReturnedCommissionApplicationResultRp : GetAgentApplicationBaseRp {
        [JsonProperty("canBeCancelled")]
        public System.Nullable<bool> CanBeCancelled { get; set; }
        [JsonProperty("canBeReviewed")]
        public System.Nullable<bool> CanBeReviewed { get; set; }
        [JsonProperty("canBeApproved")]
        public System.Nullable<bool> CanBeApproved { get; set; }
        [JsonProperty("canBeResubmitted")]
        public System.Nullable<bool> CanBeResubmitted { get; set; }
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
        public List<GetReturnedCommissionApplicationDtlResultRp> Dtl { get; set; }
    }
}