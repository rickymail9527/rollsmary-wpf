using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSummaryDetailRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }

        [JsonProperty(PropertyName = "mthType")]
        public string pMthType { get; set; }

        [JsonProperty(PropertyName = "playType")]
        public string pPlayType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

    }

    public class GetAgentSummaryDetailRp {
        private List<AgentSummaryDetailDataLstModel> _DataLst = new List<AgentSummaryDetailDataLstModel>();

        [JsonProperty(PropertyName = "totAmt")]
        public decimal TotalAmount { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentSummaryDetailDataLstModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class AgentSummaryDetailDataLstModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? Date { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amount { get; set; }

    }

}