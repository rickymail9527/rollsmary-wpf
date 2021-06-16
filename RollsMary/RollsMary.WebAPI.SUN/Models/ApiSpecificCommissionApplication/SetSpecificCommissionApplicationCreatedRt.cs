using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    [Validator(typeof(SetSpecificCommissionApplicationCreatedRtValidator))]
    public class SetSpecificCommissionApplicationCreatedRt : SetAgentApplicationCreatedRt {
        [JsonProperty("dtl")]
        public SetSpecificCommissionApplicationCreatedDtlRt[] Dtl { get; set; }
    }
}