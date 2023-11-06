using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetAgentFriendLstRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }


    public class GetAgentFriendLstRp {
        private List<AgentFriendLstModel> _Lst = new List<AgentFriendLstModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentFriendLstModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentFriendLstModel {

        [JsonProperty(PropertyName = "agentCodeInFriend")]
        public string AgentCodeIn_Friend { get; set; }

        [JsonProperty(PropertyName = "agentCNameFriend")]
        public string CName_Friend { get; set; }

        [JsonProperty(PropertyName = "agentLoginIdFriend")]
        public string AgentCode_Old_Friend { get; set; }
    }
}