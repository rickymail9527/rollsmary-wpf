using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    public class SetSpecificCommissionApplicationDtlRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal? AppliedAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("extraPoint")]
        public decimal? ExtraPoint { get; set; }
        [JsonProperty("recordState")]
        public RecordStatus RecordState { get; set; }
    }
}