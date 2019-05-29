using Newtonsoft.Json;

namespace RollsMary.Share.Helper {
    public class CallApiRpMsg {
        [JsonProperty(PropertyName = "code")]
        public int code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }
    }
}
