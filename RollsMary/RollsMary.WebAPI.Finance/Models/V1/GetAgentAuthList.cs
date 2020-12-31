using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentAuthListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAgentAuthListRp {
        private List<AgentAuthListModel> _DataLst = new List<AgentAuthListModel>();


        [JsonProperty(PropertyName = "dataList")]
        public List<AgentAuthListModel> Lst { get { return _DataLst; } set { _DataLst = value; } }

    }


    public class AgentAuthListModel {

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agentNickName")]
        public string wNickName { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

    }

}