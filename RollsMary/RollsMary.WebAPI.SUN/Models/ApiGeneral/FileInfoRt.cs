using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public class FileInfoRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("type")]
        public string Type { get; set; }
        [JsonProperty("desc")]
        public string Desc { get; set; }
        [JsonProperty("recStatus")]
        public DocumentStatus? RecStatus { get; set; }
        [JsonProperty("sizeType")]
        public DocumentSizeType? SizeType { get; set; }
        [JsonProperty("recordStatus")]
        public RecordStatus RecordStatus { get; set; }
        [JsonProperty("file")]
        public string File { get; set; }
        [JsonProperty("fileName")]
        public string FileName { get; set; }
        [JsonIgnore]
        public string RefTable { get; set; }
        [JsonIgnore]
        public long RefRID { get; set; }
    }
}