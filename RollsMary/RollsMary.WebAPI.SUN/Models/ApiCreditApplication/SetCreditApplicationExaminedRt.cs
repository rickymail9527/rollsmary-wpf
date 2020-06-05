using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [Validator(typeof(SetCreditApplicationExaminedRtValidator))]
    public class SetCreditApplicationExaminedRt
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("recStatus")]
        public CreditApplicationStatus? RecStatus { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt { get; set; }
        [JsonProperty("examinedReason")]
        public string ExaminedReason { get; set; }
        [JsonProperty("examinedBy")]
        public long ExaminedBy { get; set; }
    }
}