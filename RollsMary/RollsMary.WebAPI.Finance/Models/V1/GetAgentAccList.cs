using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentAccListRt {
        [JsonProperty(PropertyName = "agentCode")]
        public string pAgentCode { get; set; }
    }
    public class GetAgentAccListRp {
        private List<GetAgentAccListModel> _Lst = new List<GetAgentAccListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentAccListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetAgentAccListModel {
        [JsonProperty(PropertyName = "parentAgentLoginId")]
        public string ParentAgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "parentAgentCodeIn")]
        public string ParentAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "parentAgentCName")]
        public string ParentAgentCName { get; set; }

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

    }
}