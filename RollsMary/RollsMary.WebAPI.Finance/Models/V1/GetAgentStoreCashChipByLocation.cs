using Newtonsoft.Json;
using System;
using System.Collections.Generic;
namespace RollsMary.WebAPI.Finance.Models.V1 {

    public class GetAgentStoreCashChipByLocationRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }

    public class GetAgentStoreCashChipByLocationRp {
        private List<AgentStoreCashChipByLocationModel> _Lst = new List<AgentStoreCashChipByLocationModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentStoreCashChipByLocationModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }
    public class AgentStoreCashChipByLocationModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "storeCashChipHKD")]
        public decimal wAmountHKD { get; set; }

        [JsonProperty(PropertyName = "storeCashChip")]
        public decimal wAmount { get; set; }
    }
}
