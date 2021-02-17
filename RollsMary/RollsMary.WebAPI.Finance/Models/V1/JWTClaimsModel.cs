using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class JWTClaimsModel {
        [JsonProperty(PropertyName = "iss")]
        public string iss { get; set; }

        [JsonProperty(PropertyName = "jti")]
        public string jti { get; set; }

        [JsonProperty(PropertyName = "exp")]
        public string exp { get; set; }
    }
}