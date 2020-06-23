using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.PenaltyApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    [Validator(typeof(SetPenaltyApplicationCreatedRtValidator))]
    public class SetPenaltyApplicationCreatedRt : SetAgentApplicationCreatedRt {
        [JsonProperty("dtl")]
        public SetPenaltyApplicationCreatedDtlRt[] Dtl { get; set; }
    }
}