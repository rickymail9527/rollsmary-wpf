using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public abstract class GetAgentLatestCreditApplicationBaseRp : GetAgentLatestAgentApplicationBaseRp {
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt { get; set; }
        [JsonProperty("creditExpiryDate")]
        public DateTime? CreditExpiryDate { get; set; }
    }
}