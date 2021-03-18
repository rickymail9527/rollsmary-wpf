using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSummaryListRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }
    }

    public class GetAgentSummaryListRp {
        private List<AgentSummaryListDataLstModel> _DataLst = new List<AgentSummaryListDataLstModel>();

        [JsonProperty(PropertyName = "totAmtHKDCurMth")]
        public decimal TotalAmountHKDCurMth { get; set; }

        [JsonProperty(PropertyName = "totAmtHKDLastMth")]
        public decimal TotalAmountHKDLastMth { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentSummaryListDataLstModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class AgentSummaryListDataLstModel {
        private List<AgentSummaryListDetailLstModel> _DetailLst = new List<AgentSummaryListDetailLstModel>();

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amtCurMth")]
        public decimal AmountCurMth { get; set; }

        [JsonProperty(PropertyName = "amtLastMth")]
        public decimal AmountLastMth { get; set; }

        [JsonProperty(PropertyName = "amtAPlayCurMth")]
        public decimal AmountAPlayCurMth { get; set; }

        [JsonProperty(PropertyName = "amtAPlayLastMth")]
        public decimal AmountAPlayLastMth { get; set; }

        [JsonProperty(PropertyName = "amtBPlayCurMth")]
        public decimal AmountBPlayCurMth { get; set; }

        [JsonProperty(PropertyName = "amtBPlayLastMth")]
        public decimal AmountBPlayLastMth { get; set; }

        [JsonProperty(PropertyName = "detailList")]
        public List<AgentSummaryListDetailLstModel> DetailLst { get { return _DetailLst; } set { _DetailLst = value; } }
    }

    public class AgentSummaryListDetailLstModel {
        [JsonProperty(PropertyName = "showType")]
        public string ShowType { get; set; }

        [JsonProperty(PropertyName = "selfAmtAPlayCurMth")]
        public decimal SelfAmountAPlayCurMth { get; set; }

        [JsonProperty(PropertyName = "selfAmtAPlayLastMth")]
        public decimal SelfAmountAPlayLastMth { get; set; }

        [JsonProperty(PropertyName = "subAmtAPlayCurMth")]
        public decimal SubAmountAPlayCurMth { get; set; }

        [JsonProperty(PropertyName = "subAmtAPlayLastMth")]
        public decimal SubAmountAPlayLastMth { get; set; }

        [JsonProperty(PropertyName = "selfAmtBPlayCurMth")]
        public decimal SelfAmountBPlayCurMth { get; set; }

        [JsonProperty(PropertyName = "selfAmtBPlayLastMth")]
        public decimal SelfAmountBPlayLastMth { get; set; }

        [JsonProperty(PropertyName = "subAmtBPlayCurMth")]
        public decimal SubAmountBPlayCurMth { get; set; }

        [JsonProperty(PropertyName = "subAmtBPlayLastMth")]
        public decimal SubAmountBPlayLastMth { get; set; }


    }

}