using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    public class SetSpecificCommissionApplicationCreatedDtlRt {
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("extraPoint")]
        public decimal? ExtraPoint { get; set; }
    }
}