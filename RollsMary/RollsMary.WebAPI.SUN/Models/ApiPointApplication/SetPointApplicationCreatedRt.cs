using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.PointApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    [Validator(typeof(SetPointApplicationCreatedRtValidator))]
    public class SetPointApplicationCreatedRt : SetAgentApplicationCreatedRt {
        [JsonProperty("dtl")]
        public SetPointApplicationCreatedDtlRt[] Dtl { get; set; }
    }
}