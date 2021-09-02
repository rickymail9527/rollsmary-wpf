using Newtonsoft.Json;
using System.Collections.Generic;


namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentTotCommissionDtlRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAgentTotCommissionDtlRp {
        private List<GetAgentTotCommissionDtlModel> _Lst = new List<GetAgentTotCommissionDtlModel>();

        [JsonProperty(PropertyName = "totPrevMthCommHKD")]
        public decimal TotalPrevMthCommHKD { get; set; }

        [JsonProperty(PropertyName = "totCurMthCommHKD")]
        public decimal TotalCurMthCommHKD { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentTotCommissionDtlModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetAgentTotCommissionDtlModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "agentCodein")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "curMthComm")]
        public decimal CurMthComm { get; set; }

        [JsonProperty(PropertyName = "prevMthComm")]
        public decimal PrevMthComm { get; set; }
    }
}