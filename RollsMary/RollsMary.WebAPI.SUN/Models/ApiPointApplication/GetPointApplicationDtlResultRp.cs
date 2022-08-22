using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    public class GetPointApplicationDtlResultRp {
        [JsonProperty("rowID")]
        public long RowID;
        [JsonProperty("mainType")]
        public string MainType;
        [JsonProperty("subType")]
        public string SubType;
        [JsonProperty("period")]
        public string Period;
    }
}