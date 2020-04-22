using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [Validator(typeof(SetCreditApplicationRtValidator))]
    public class SetCreditApplicationRt
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("recStatus")]
        public CreditApplicationStatus? RecStatus { get; set; }
        [JsonProperty("creditType")]
        public string CreditType { get; set; }
        [JsonProperty("effectiveDate")]
        public DateTime EffectiveDate { get; set; }
        [JsonProperty("creditExpiryDate")]
        public DateTime? CreditExpiryDate { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("appliedReason")]
        public string AppliedReason { get; set; }
        [JsonProperty("examinedReason")]
        public string ExaminedReason { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}