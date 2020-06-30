using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    [Validator(typeof(SetAgentApplicationResubmittedRtValidator))]
    public class SetAccountApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("dtl")]
        public SetAccountApplicationDtlRt[] Dtl { get; set; }
    }
}