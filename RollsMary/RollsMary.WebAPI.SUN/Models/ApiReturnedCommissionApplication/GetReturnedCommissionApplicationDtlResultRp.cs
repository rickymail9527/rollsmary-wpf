using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    public class GetReturnedCommissionApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt;
        [JsonProperty("currCode")]
        public string CurrCode;
    }
}