using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetCancelTransferCentreAccHistoryRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeInFriend")]
        public string pAgentCodeIn_Friend { get; set; }
    }
    
    
    public class SetCancelTransferCentreAccHistoryRp {

    }
}