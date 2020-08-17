using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.ShareApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [Validator(typeof(SetShareApplicationCreatedRtValidator))]
    public class SetShareApplicationCreatedRt : SetAgentApplicationCreatedRt {
        [JsonProperty("dtl")]
        public SetShareApplicationCreatedDtlRt[] Dtl { get; set; }
    }
}