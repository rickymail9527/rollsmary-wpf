using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    [Validator(typeof(SetSpecificCommissionApplicationResubmittedRtValidator))]
    public class SetSpecificCommissionApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("dtl")]
        public SetSpecificCommissionApplicationDtlRt[] Dtl { get; set; }
    }
}