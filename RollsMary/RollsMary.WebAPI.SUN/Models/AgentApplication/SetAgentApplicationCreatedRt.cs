using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [Validator(typeof(SetAgentApplicationCreatedRtValidator))]
    public class SetAgentApplicationCreatedRt {
        [JsonProperty("createdBy")]
        public long CreatedBy { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
    }
}