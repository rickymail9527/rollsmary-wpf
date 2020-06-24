using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    public class SetPointApplicationDtlRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("subType")]
        public string SubType { get; set; }
        [JsonProperty("period")]
        public string Period { get; set; }
        [JsonProperty("recordState")]
        public RecordStatus RecordState { get; set; }
    }
}