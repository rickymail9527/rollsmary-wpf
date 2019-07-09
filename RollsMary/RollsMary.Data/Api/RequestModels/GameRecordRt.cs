using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class GameRecordRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }

        [JsonProperty(PropertyName = "pageNo")]
        public int pageNo { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public long pageSize { get; set; }
    }
}
