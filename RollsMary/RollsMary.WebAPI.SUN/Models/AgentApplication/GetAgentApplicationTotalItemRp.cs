using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using RollsMary.Share.Global.Constants;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    public class GetAgentApplicationTotalItemRp {
        private AgentApplicationStatus _key;
        [JsonProperty("key")]
        [JsonConverter(typeof(StringEnumConverter))]
        public AgentApplicationStatus Key {
            get {
                if (_key == AgentApplicationStatus.UNKNOWN)
                    _key = (AgentApplicationStatus)RecStatus;
                return _key;
            }
        }
        [JsonIgnore]
        public char RecStatus { get; set; }
        [JsonIgnore]
        public bool IsOnlyApproverRole { get; set; }
        [JsonProperty("total")]
        public int Total { get; set; }
    }
}