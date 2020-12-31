using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.Data.Api.ResponseModels {
    public class OperationMonitorTableRp : CallApiRpMsg {
        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }

        [JsonProperty(PropertyName = "tableName")]
        public string tableName { get; set; }
    }
}
