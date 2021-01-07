using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [Validator(typeof(SetReturnedCommissionApplicationResubmittedRtValidator))]
    public class SetReturnedCommissionApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("dtl")]
        public SetReturnedCommissionApplicationDtlRt[] Dtl { get; set; }
    }
}