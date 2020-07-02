using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    public class GetSpecificCommissionApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("mainType")]
        public string MainType;
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt;
        [JsonProperty("currCode")]
        public string CurrCode;
        [JsonProperty("extraPoint")]
        public decimal? ExtraPoint;
    }
}