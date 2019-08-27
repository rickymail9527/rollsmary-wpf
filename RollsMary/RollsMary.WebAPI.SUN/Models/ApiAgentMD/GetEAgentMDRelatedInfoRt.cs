using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [JsonObject]
    [Validator(typeof(GetEAgentMDRelatedInfoRtValidator))]
    public class GetEAgentMDRelatedInfoRt
    {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("userID")]
        public long UserID { get; set; }
    }
}