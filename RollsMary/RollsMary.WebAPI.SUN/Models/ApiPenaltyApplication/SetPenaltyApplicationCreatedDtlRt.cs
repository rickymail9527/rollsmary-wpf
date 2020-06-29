using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    public class SetPenaltyApplicationCreatedDtlRt {
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
    }
}