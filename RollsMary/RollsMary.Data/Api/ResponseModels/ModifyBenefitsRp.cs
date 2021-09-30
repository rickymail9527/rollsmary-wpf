using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.Data.Api.ResponseModels {
    public class ModifyBenefitsRp : CallApiRpMsg {
        [JsonProperty(PropertyName = "status_code")]
        public int status_code { get; set; }
    }
}
