using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSummaryInHKDRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

    }

    public class GetAgentSummaryInHKDRp {
        private List<AgentSummaryInHKDModel> _Lst = new List<AgentSummaryInHKDModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentSummaryInHKDModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentSummaryInHKDModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "totCapitalHKD")]
        public decimal wSumCapital { get; set; }

        [JsonProperty(PropertyName = "totStoreCashChipHKD")]
        public decimal wSumChip { get; set; }

        [JsonProperty(PropertyName = "totRollingHKD")]
        public decimal wSumRoll { get; set; }

        [JsonProperty(PropertyName = "totWinLossHKD")]
        public decimal wSumWinLoss { get; set; }

        [JsonProperty(PropertyName = "expense")]
        public decimal wExpense { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

    }

}