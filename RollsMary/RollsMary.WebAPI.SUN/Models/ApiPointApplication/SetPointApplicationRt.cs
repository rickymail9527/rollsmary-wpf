using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.PointApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    [Validator(typeof(SetPointApplicationRtValidator))]
    public class SetPointApplicationRt : SetAgentApplicationRt {
        [JsonProperty("dtl")]
        public SetPointApplicationDtlRt[] Dtl { get; set; }
    }
}