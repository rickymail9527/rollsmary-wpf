using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentBalRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }

    public class GetAgentBalRp {
        private List<AgentBalModel> _Lst = new List<AgentBalModel>();

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "totAmtHKD")]
        public decimal TotalAmountHKD { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentBalModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class AgentBalModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amount { get; set; }

        [JsonProperty(PropertyName = "chipBAmt")]
        public decimal ChipBAmt { get; set; }

        [JsonProperty(PropertyName = "chipIAmt")]
        public decimal ChipIAmt { get; set; }

        [JsonProperty(PropertyName = "mthInterestAmt")]
        public decimal MthInterestAmt { get; set; }

        [JsonProperty(PropertyName = "capitalAmt")]
        public decimal CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "commAmt")]
        public decimal CommissionAmt { get; set; }

    }
}