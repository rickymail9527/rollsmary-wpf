using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.ShareApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    [Validator(typeof(SetShareApplicationResubmittedRtValidator))]
    public class SetShareApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("dtl")]
        public SetShareApplicationDtlRt[] Dtl { get; set; }
    }
}