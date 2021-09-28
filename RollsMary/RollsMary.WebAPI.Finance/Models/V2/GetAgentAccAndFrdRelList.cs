using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetAgentAccWithFrdRelListRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string pAgentCode_Target { get; set; }
    }

    public class GetAgentAccAndFrdRelListRp {
        private List<AgentAccAndFrdRelListModel> _Lst = new List<AgentAccAndFrdRelListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentAccAndFrdRelListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentAccAndFrdRelListModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string CName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string AccountType { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string AuthIdentity { get; set; }

        [JsonProperty(PropertyName = "isFriend")]
        public string IsFriend { get; set; }

        [JsonProperty(PropertyName = "agentCNameFriend")]
        public string AgentCName_Friend { get; set; }

    }
}