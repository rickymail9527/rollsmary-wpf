using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [Validator(typeof(SetCreditControlAssetRtValidator))]
    public class SetCreditControlAssetRt : SetCreditControlAssetBase {
        [JsonProperty("creditControlAssetList")]
        public SetCreditControlAsset[] CreditControlAssetList { get; set; }
    }
}