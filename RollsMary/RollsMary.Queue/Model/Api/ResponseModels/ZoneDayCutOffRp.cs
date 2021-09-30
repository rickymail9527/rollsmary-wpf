using Newtonsoft.Json;

namespace RollsMary.Queue.Model.Api.ResponseModels {
    public class ZoneDayCutOffRp {
        [JsonProperty(PropertyName = "code")]
        public string code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }
    }
}
