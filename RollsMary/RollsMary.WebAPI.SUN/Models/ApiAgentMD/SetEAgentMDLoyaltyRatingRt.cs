using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [Validator(typeof(SetEAgentMDLoyaltyRatingRtValidator))]
    public class SetEAgentMDLoyaltyRatingRt : SetEAgentMDInfoBase
    {
        [JsonProperty("loyaltyRating")]
        public string wLoyaltyRating { get; set; }
    }
}