using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class OperationMonitorTableRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }
    }
}
