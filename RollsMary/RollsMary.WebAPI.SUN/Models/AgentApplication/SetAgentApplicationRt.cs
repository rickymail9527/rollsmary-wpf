using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [Validator(typeof(SetAgentApplicationRtValidator))]
    public class SetAgentApplicationRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("recStatus")]
        public AgentApplicationStatus? RecStatus { get; set; }
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
        [JsonProperty("examinedReason")]
        public string ExaminedReason { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}