using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.Data.Api.ResponseModels {
    public class ModifyBenefitsRp : CallApiRpMsg {
        [JsonProperty(PropertyName = "errorCode")]
        public int errorCode { get; set; }

        [JsonProperty(PropertyName = "errorMessage")]
        public string errorMessage { get; set; }
    }
}
