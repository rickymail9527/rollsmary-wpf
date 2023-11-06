using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentInfoDtlByTypeRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }

    public class GetSubAgentInfoDtlByTypeRp {
        private List<SubAgentInfoDtlByTypeModel> _Lst = new List<SubAgentInfoDtlByTypeModel>();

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

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentInfoDtlByTypeModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SubAgentInfoDtlByTypeModel {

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