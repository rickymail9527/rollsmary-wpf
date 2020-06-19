using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [Validator(typeof(SetCreditApplicationCreatedDtlRtValidator))]
    public class SetCreditApplicationCreatedDtlRt {
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("subType")]
        public string SubType { get; set; }
    }
}