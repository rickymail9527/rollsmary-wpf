using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    [Validator(typeof(SetAgentApplicationResubmittedRtValidator))]
    public class SetPointApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("dtl")]
        public SetPointApplicationDtlRt[] Dtl { get; set; }
    }
}