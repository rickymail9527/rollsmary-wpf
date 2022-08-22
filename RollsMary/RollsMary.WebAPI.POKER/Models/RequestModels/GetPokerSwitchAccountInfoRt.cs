using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerSwitchAccountInfoRt : ResponseBaseModel {
        [JsonProperty(PropertyName = "agent_id")]
        public long? AgentID { get; set; }

        [JsonProperty(PropertyName = "auth_id")]
        public long? auth_id { get; set; }

        [JsonProperty(PropertyName = "password")]
        public string Password { get; set; }
    }
}
