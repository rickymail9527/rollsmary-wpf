using Newtonsoft.Json;

namespace RollsMary.Data.Api.ResponseModels.Place {
    public class CreateLiveGameAdmissionRp {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }
    }
}
