using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    public class GetPenaltyApplicationBaseDtlResultRp {
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt;
        [JsonProperty("currCode")]
        public string CurrCode;
    }
}