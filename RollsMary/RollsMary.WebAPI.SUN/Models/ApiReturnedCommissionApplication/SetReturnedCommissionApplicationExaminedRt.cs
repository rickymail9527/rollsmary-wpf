using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [Validator(typeof(SetAgentApplicationExaminedRtValidator))]
    public class SetReturnedCommissionApplicationExaminedRt : SetAgentApplicationExaminedRt {
        [JsonProperty("dtl")]
        public SetReturnedCommissionApplicationDtlRt[] Dtl { get; set; }
    }
}