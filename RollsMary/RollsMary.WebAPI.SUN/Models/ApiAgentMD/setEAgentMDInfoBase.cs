using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [JsonObject]
    [Validator(typeof(SetEAgentMDInfoBaseValidator))]
    public abstract class SetEAgentMDInfoBase
    {
        [JsonProperty("refRID")]
        public long wRefRID { get; set; }
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty("updBy")]
        public long wUpdBy { get; set; }
    }
}