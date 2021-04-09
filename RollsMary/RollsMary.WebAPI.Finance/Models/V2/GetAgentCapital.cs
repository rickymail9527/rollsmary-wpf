using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentCapitalRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAgentCapitalRp {
        private List<AgentCapitalModel> _Lst = new List<AgentCapitalModel>();

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "totAmtHKD")]
        public decimal TotalAmountHKD { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentCapitalModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentCapitalModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amount { get; set; }

    }

}