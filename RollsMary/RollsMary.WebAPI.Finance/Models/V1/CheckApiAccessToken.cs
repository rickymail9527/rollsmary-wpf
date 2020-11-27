using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class CheckApiAccessTokenRt {
        [JsonProperty(PropertyName = "token")]
        public string token { get; set; }
    }

    public class CheckApiAccessTokenRp {

        public string data { get; set; }
    }

}