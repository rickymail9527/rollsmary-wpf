using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    [Validator(typeof(SetAgentApplicationExaminedRtValidator))]
    public class SetAccountApplicationExaminedRt : SetAgentApplicationExaminedRt {
        [JsonProperty("dtl")]
        public SetAccountApplicationDtlRt[] Dtl { get; set; }
    }
}