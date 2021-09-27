using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    public class GetPenaltyApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("mainType")]
        public string MainType;
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt;
        [JsonProperty("currCode")]
        public string CurrCode;
    }
}