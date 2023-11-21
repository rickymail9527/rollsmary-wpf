using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSearchRt {
        [JsonProperty(PropertyName = "agentCode")]
        public string pAgentCode { get; set; }

        [JsonProperty(PropertyName = "top")]
        public int pTop { get; set; }
    }

    public class GetAgentSearchRp {
        private List<GetAgentSearchModel> _Lst = new List<GetAgentSearchModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentSearchModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetAgentSearchModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agentAuthIdentity")]
        public string wAuthIdentity { get; set; }
    }
}
