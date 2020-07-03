using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public abstract class GetCreditApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt { get; set; }
    }
}