using Newtonsoft.Json;

namespace RollsMary.Data.Api.ResponseModels {
    public class ModifyBenefitsRp {
        [JsonProperty(PropertyName = "errorCode")]
        public int errorCode { get; set; }

        [JsonProperty(PropertyName = "errorMessage")]
        public string errorMessage { get; set; }
    }
}
