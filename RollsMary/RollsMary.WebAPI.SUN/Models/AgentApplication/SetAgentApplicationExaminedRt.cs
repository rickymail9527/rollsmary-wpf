using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [Validator(typeof(SetAgentApplicationExaminedRtValidator))]
    public class SetAgentApplicationExaminedRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("recStatus")]
        public AgentApplicationStatus? RecStatus { get; set; }
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
        [JsonProperty("examinedReason")]
        public string ExaminedReason { get; set; }
        [JsonProperty("examinedBy")]
        public long ExaminedBy { get; set; }
    }
}