using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2
{
    public class GetAgentInHouseSummaryByCageRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }
    }

    public class GetAgentInHouseSummaryByCageRp {
        private List<AgentInHouseSummaryByCageModel> _Lst = new List<AgentInHouseSummaryByCageModel>();


        [JsonProperty(PropertyName = "dataList")]
        public List<AgentInHouseSummaryByCageModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentInHouseSummaryByCageModel {
    
        [JsonProperty(PropertyName = "compNo")]
        public int? wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string wCageCName { get; set; }

        [JsonProperty(PropertyName = "rollingAmtHKD")]
        public decimal wRollingAmtHKD { get; set; }

        [JsonProperty(PropertyName = "rollingAmtAHKD")]
        public decimal wRollingAmtAHKD { get; set; }

        [JsonProperty(PropertyName = "rollingAmtBHKD")]
        public decimal wRollingAmtBHKD { get; set; }

    }
}