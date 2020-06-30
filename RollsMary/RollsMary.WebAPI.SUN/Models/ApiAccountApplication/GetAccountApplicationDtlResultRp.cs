using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    public class GetAccountApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("mainType")]
        public string MainType;
        [JsonProperty("subType")]
        public string SubType;
    }
}