using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    public class GetShareApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("mainType")]
        public string MainType;
        [JsonProperty("quantity")]
        public int Quantity;
    }
}