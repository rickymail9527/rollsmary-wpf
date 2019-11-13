using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {

    public class OptionView {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("key")]
        public string Key { get; set; }
        [JsonProperty("title")]
        public string Title { get; set; }
        [JsonProperty("refRID")]
        public long? RefRID { get; set; }
        [JsonProperty("level")]
        public int Level { get; set; }
        [JsonIgnore]
        public string RecType { get; set; }
        [JsonIgnore]
        public string Desc { get; set; }
    }
}