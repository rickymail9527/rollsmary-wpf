using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    [Validator(typeof(SetAgentApplicationExaminedRtValidator))]
    public class SetSpecificCommissionApplicationExaminedRt : SetAgentApplicationExaminedRt {
        [JsonProperty("dtl")]
        public SetSpecificCommissionApplicationDtlRt[] Dtl { get; set; }
    }
}