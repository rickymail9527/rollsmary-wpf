using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AccountApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    [Validator(typeof(SetAccountApplicationRtValidator))]
    public class SetAccountApplicationRt : SetAgentApplicationRt {
        [JsonProperty("dtl")]
        public SetAccountApplicationDtlRt[] Dtl { get; set; }
    }
}