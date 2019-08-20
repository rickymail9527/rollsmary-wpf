using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [Validator(typeof(SetCreditApplicationCreatedRtValidator))]
    public class SetCreditApplicationCreatedRt
    {
        [JsonProperty("createdBy")]
        public long CreatedBy { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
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
    }
}