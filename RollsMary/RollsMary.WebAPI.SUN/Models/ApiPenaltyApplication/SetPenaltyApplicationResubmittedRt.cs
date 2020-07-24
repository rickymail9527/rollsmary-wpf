using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.PenaltyApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    [Validator(typeof(SetPenaltyApplicationResubmittedRtValidator))]
    public class SetPenaltyApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("dtl")]
        public SetPenaltyApplicationDtlRt[] Dtl { get; set; }
    }
}