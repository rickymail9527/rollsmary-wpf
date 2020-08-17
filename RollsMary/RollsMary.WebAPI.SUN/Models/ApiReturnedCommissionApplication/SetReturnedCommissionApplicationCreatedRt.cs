using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [Validator(typeof(SetReturnedCommissionApplicationCreatedRtValidator))]
    public class SetReturnedCommissionApplicationCreatedRt : SetAgentApplicationCreatedRt {
        [JsonProperty("dtl")]
        public SetReturnedCommissionApplicationCreatedDtlRt[] Dtl { get; set; }
    }
}