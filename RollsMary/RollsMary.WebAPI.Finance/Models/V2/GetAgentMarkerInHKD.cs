using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentMarkerInHKDRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }
    }

    public class GetAgentMarkerInHKDRp {
        private List<AgentMarkerInHKDModel> _Lst = new List<AgentMarkerInHKDModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentMarkerInHKDModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentMarkerInHKDModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "marker")]
        public decimal wSumIOU { get; set; }


    }

}