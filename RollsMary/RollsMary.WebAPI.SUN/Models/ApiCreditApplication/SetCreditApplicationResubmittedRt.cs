using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [Validator(typeof(SetCreditApplicationResubmittedRtValidator))]
    public class SetCreditApplicationResubmittedRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt { get; set; }
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
        [JsonProperty("resubmittedBy")]
        public long ResubmittedBy { get; set; }
    }
}