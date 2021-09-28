using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.PenaltyApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    [Validator(typeof(SetPenaltyApplicationRtValidator))]
    public class SetPenaltyApplicationRt : SetAgentApplicationRt {

        [JsonProperty("dtl")]
        public SetPenaltyApplicationDtlRt[] Dtl { get; set; }
    }
}