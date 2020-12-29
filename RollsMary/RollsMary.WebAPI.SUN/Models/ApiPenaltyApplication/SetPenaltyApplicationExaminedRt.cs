using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    [Validator(typeof(SetAgentApplicationExaminedRtValidator))]
    public class SetPenaltyApplicationExaminedRt : SetAgentApplicationExaminedRt {
        [JsonProperty("dtl")]
        public SetPenaltyApplicationDtlRt[] Dtl { get; set; }
    }
}