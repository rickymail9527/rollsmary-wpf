using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentCreditTotalRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetSubAgentCreditTotalRp {
        private List<AgentCreditTotalModel> _Lst = new List<AgentCreditTotalModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentCreditTotalModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentCreditTotalModel {

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "credit")]
        public decimal Credit { get; set; }

        [JsonProperty(PropertyName = "creditUsed")]
        public decimal CreditUsed { get; set; }

        [JsonProperty(PropertyName = "creditBal")]
        public decimal CreditBal { get; set; }
    }
}