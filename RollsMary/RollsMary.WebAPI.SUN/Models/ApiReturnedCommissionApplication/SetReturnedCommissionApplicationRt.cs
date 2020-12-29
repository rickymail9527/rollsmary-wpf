using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [Validator(typeof(SetReturnedCommissionApplicationRtValidator))]
    public class SetReturnedCommissionApplicationRt : SetAgentApplicationRt {

        [JsonProperty("dtl")]
        public SetReturnedCommissionApplicationDtlRt[] Dtl { get; set; }
    }
}