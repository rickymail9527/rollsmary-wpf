using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [Validator(typeof(SetAgentApplicationResubmittedRtValidator))]
    public class SetAgentApplicationResubmittedRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
        [JsonProperty("resubmittedBy")]
        public long ResubmittedBy { get; set; }
    }
}