using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class RemoveAgentFriendLstRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeInFriend")]
        public string pAgentCodeIn_Friend { get; set; }
    }
    
    
    public class RemoveAgentFriendLstRp {

    }
}