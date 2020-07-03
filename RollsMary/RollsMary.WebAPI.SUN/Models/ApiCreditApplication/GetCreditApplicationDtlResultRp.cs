using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public class GetCreditApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("mainType")]
        public string MainType;
        [JsonProperty("subType")]
        public string SubType;
    }
}