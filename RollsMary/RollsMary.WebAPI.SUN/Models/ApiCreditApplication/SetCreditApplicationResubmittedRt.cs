using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [Validator(typeof(SetCreditApplicationResubmittedRtValidator))]
    public class SetCreditApplicationResubmittedRt : SetAgentApplicationResubmittedRt {
        [JsonProperty("subRecType")]
        public Share.Global.Constants.AgentApplication.SubRecType SubRecType { get; set; }
        [JsonProperty("creditExpiryDate")]
        public DateTime? CreditExpiryDate { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("dtl")]
        public SetCreditApplicationDtlRt[] Dtl { get; set; }
    }
}