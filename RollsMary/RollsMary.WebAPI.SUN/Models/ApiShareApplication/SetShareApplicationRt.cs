using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.ShareApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [Validator(typeof(SetShareApplicationRtValidator))]
    public class SetShareApplicationRt : SetAgentApplicationRt {
        [JsonProperty("dtl")]
        public SetShareApplicationDtlRt[] Dtl { get; set; }
    }
}