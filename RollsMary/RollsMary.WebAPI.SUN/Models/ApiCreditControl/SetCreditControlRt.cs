using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [Validator(typeof(SetCreditControlRtValidator))]
    public class SetCreditControlRt : SetCreditControlBase {
        [JsonProperty("creditControlList")]
        public SetCreditControl[] CreditControlList { get; set; }
    }
}