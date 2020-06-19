using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    public class GetReturnedCommissionApplicationBaseDtlResultRp {
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt;
        [JsonProperty("currCode")]
        public string CurrCode;
    }
}