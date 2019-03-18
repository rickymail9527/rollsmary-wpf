using Newtonsoft.Json;

namespace RollsMary.Data.Api.ResponseModels {
    public class OperationMonitorTableRp {
        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }

        [JsonProperty(PropertyName = "tableName")]
        public string tableName { get; set; }
    }
}
