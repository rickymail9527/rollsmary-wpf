using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentMD;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [JsonObject]
    [Validator(typeof(GetEAgentMDRelatedInfoRtValidator))]
    public class GetEAgentMDTelListRt : GetEAgentMDRelatedInfoRt {
        [JsonProperty("recType")]
        public string RecType { get; set; }
    }
}