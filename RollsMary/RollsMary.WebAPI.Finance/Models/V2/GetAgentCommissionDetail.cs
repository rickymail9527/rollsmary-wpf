using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentCommissionDetailRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public String AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public String YearMth { get; set; }
        [JsonProperty(PropertyName = "currCode")]
        public String CurrCode { get; set; }

    }

    public class GetAgentCommissionDetailApiRt : BaseReq {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public String AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public String YearMth { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public String CurrCode { get; set; }
    }

    public class GetAgentCommissionDetailRp : BaseReponseModel {
        private List<GetAgentCommissionDetailModel> _Lst = new List<GetAgentCommissionDetailModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentCommissionDetailModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetAgentCommissionDetailModel {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }
        [JsonProperty(PropertyName = "cageName")]
        public string CageName { get; set; }
        [JsonProperty(PropertyName = "yearMth")]
        public string YearMth { get; set; }
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agentDisplay")]
        public string AgentDisplay { get; set; }
        [JsonProperty(PropertyName = "tranNo")]
        public string TranNo { get; set; }
        [JsonProperty(PropertyName = "rollDateTime")]
        public DateTime RollDateTime { get; set; }
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }
        [JsonProperty(PropertyName = "rolling")]
        public decimal Rolling { get; set; }
        [JsonProperty(PropertyName = "comm_Total")]
        public decimal CommTotal { get; set; }
        [JsonProperty(PropertyName = "comm_TotalHKD")]
        public decimal CommTotalHKD { get; set; }
        [JsonProperty(PropertyName = "recType")]
        public string RecType { get; set; }
        [JsonProperty(PropertyName = "isCurrent")]
        public string IsCurrent { get; set; }


    }

    public class GetAgentCommissionDetailResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentCommissionDetailModel> Result { get; set; }
    }
}