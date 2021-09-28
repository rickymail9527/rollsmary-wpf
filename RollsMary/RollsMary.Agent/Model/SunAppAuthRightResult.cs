using Newtonsoft.Json;

namespace RollsMary.Agent.Model {
    public class SunAppAuthRightResult {

        [JsonProperty(PropertyName = "status_code")]
        public int wStatusCode { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }
    }
}
