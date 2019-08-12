using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [JsonObject]
    [Validator(typeof(GetEAgentMDRelatedInfoRtValidator))]
    public class GetEAgentMDRelatedInfoRt
    {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
    }
}