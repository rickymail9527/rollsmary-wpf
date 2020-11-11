using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentRollingByMonthsRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "showMth")]
        public int pShowMth { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

    }

    public class GetSubAgentRollingByMonthsRp {
        private List<AgentRollingByMonthsModel> _Lst = new List<AgentRollingByMonthsModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentRollingByMonthsModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentRollingByMonthsModel {
        [JsonProperty(PropertyName = "mth")]
        public int wMonth { get; set; }

        [JsonProperty(PropertyName = "currCodeTT")]
        public string wCurrCode_TT { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "rollingAmt")]
        public decimal wRoll { get; set; }
    }
}