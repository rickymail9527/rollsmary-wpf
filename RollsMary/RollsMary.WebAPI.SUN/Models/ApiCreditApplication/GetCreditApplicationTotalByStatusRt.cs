using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    [Validator(typeof(GetCreditApplicationTotalByStatusRtValidator))]
    public class GetCreditApplicationTotalByStatusRt
    {
        [JsonProperty("userID")]
        public long UserID { get; set; }
        [JsonProperty("creditType")]
        public string CreditType { get; set; }
        [JsonProperty("keywords")]
        public string Keywords { get; set; }
    }
}