using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentCommDetailRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }
    }

    public class GetSubAgentCommDetailRp {
        private List<SubAgentCommDetailModel> _DataLst = new List<SubAgentCommDetailModel>();

        [JsonProperty(PropertyName = "totComm")]
        public decimal TotalComm { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentCommDetailModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }

    }
    public class SubAgentCommDetailModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "rollingCurMth")]
        public decimal RollingCurMth { get; set; }

        [JsonProperty(PropertyName = "commCurMth")]
        public decimal CommCurMth { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public string CompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }

    }
}