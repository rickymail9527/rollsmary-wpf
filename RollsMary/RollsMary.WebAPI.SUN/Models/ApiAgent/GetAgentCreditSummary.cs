using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    public class GetAgentCreditSummary {
        [JsonProperty("directCreditAmt")]
        public decimal? DirectCreditAmt { get; set; }
        [JsonProperty("TempCreditAmt")]
        public decimal? TempCreditAmt { get; set; }
        [JsonProperty("TotalCreditDebitAmt")]
        public decimal? TotalCreditDebitAmt { get; set; }
        [JsonProperty("TotalOverdueAmt")]
        public decimal? TotalOverdueAmt { get; set; }
        [JsonProperty("loyalityRating")]
        public string LoyalityRating { get; set; }
    }
}