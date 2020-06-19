using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    public class GetSpecificCommissionApplicationBaseDtlResultRp {
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt;
        [JsonProperty("currCode")]
        public string CurrCode;
    }
}