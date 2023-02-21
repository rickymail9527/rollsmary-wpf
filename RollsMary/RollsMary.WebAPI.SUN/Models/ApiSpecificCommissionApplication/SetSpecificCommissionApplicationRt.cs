using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    [Validator(typeof(SetSpecificCommissionApplicationRtValidator))]
    public class SetSpecificCommissionApplicationRt : SetAgentApplicationRt {

        [JsonProperty("dtl")]
        public SetSpecificCommissionApplicationDtlRt[] Dtl { get; set; }
    }
}