using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationCreatedDtlRt {
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
    }
}