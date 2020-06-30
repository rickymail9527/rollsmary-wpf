using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AccountApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    [Validator(typeof(SetAccountApplicationCreatedRtValidator))]
    public class SetAccountApplicationCreatedRt : SetAgentApplicationCreatedRt {
        [JsonProperty("dtl")]
        public SetAccountApplicationCreatedDtlRt[] Dtl { get; set; }
    }
}