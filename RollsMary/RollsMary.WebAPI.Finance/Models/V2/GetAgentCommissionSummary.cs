using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentCommissionSummaryRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public String AgentCodeIn { get; set; }
    }

    public class GetAgentCommissionSummaryApiRt : BaseReq {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public String AgentCodeIn { get; set; }
    }


    public class GetAgentCommissionSummaryRp : BaseReponseModel {
        private List<GetAgentCommissionSummaryModel> _Lst = new List<GetAgentCommissionSummaryModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentCommissionSummaryModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetAgentCommissionSummaryModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }
        [JsonProperty(PropertyName = "prevYearMth")]
        public string PrevYearMth { get; set; }
        [JsonProperty(PropertyName = "prevComm_Total")]
        public decimal PrevCommTotal { get; set; }
        [JsonProperty(PropertyName = "prevComm_TotalHKD")]
        public decimal PrevCommTotalHKD { get; set; }
        [JsonProperty(PropertyName = "currYearMth")]
        public string CurrYearMth { get; set; }
        [JsonProperty(PropertyName = "currComm_Total")]
        public decimal CurrCommTotal { get; set; }
        [JsonProperty(PropertyName = "currComm_TotalHKD")]
        public decimal CurrCommTotalHKD { get; set; }

    }

    public class GetAgentCommissionSummaryResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentCommissionSummaryModel> Result { get; set; }
    }

}