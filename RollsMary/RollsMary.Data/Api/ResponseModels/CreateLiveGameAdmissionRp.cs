using Newtonsoft.Json;

namespace RollsMary.Data.Api.ResponseModels {
    public class CreateLiveGameAdmissionRp {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }
    }
}
