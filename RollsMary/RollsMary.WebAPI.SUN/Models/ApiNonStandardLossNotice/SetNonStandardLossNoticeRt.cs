using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [Validator(typeof(SetNonStandardLossNoticeRtValidator))]
    public class SetNonStandardLossNoticeRt : SetNonStandardLossNoticeBase {
        [JsonProperty("nonStandardLossNoticeList")]
        public SetNonStandardLossNotice[] NonStandardLossNoticeList { get; set; }
    }
}