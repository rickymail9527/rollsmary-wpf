using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentTypeListRt {
    }

    public class GetAgentTypeListRp {
        private List<AgentTypeListModel> _Lst = new List<AgentTypeListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentTypeListModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }

    public class AgentTypeListModel {
        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string wAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string wTitle { get; set; }
    }

}