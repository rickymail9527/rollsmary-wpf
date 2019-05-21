using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.Data.Api.ResponseModels {
    public class CreateLiveGameAdmissionRp: CallApiRpMsg {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }
    }
}
