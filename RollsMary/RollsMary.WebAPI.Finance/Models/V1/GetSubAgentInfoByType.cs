using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentInfoByTypeRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }
    }

    public class GetSubAgentInfoByTypeRp {
        private List<SubAgentInfoByTypeDataListModel> _DataLst = new List<SubAgentInfoByTypeDataListModel>();

        [JsonProperty(PropertyName = "amtHKD")]
        public decimal AmountHKD { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentInfoByTypeDataListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }

    }

    public class SubAgentInfoByTypeDataListModel {
        private List<SubAgentInfoByTypeDetailListModel> _DetailLst = new List<SubAgentInfoByTypeDetailListModel>();

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amount { get; set; }

        [JsonProperty(PropertyName = "detailList")]
        public List<SubAgentInfoByTypeDetailListModel> DetailLst { get { return _DetailLst; } set { _DetailLst = value; } }
    }

    public class SubAgentInfoByTypeDetailListModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "totAmt")]
        public decimal TotalAmount { get; set; }

        [JsonProperty(PropertyName = "selfAmt")]
        public decimal SelfAmount { get; set; }

        [JsonProperty(PropertyName = "subDirectDownCount")]
        public int SubDirectDownCount { get; set; }

        [JsonProperty(PropertyName = "subAmt")]
        public decimal SubAmount { get; set; }

        [JsonProperty(PropertyName = "amtAPlay")]
        public decimal AmountAPlay { get; set; }

        [JsonProperty(PropertyName = "amtBPlay")]
        public decimal AmountBPlay { get; set; }
    }
}