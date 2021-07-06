using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentMarkerDetailByTypeRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

    }

    public class GetAgentMarkerDetailByTypeRp {
        private List<AgentMarkerDetailDataLstModel> _DataLst = new List<AgentMarkerDetailDataLstModel>();

        [JsonProperty(PropertyName = "totIOUAmt")]
        public decimal TotalIouAmount { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentMarkerDetailDataLstModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class AgentMarkerDetailDataLstModel {
        private List<AgentMarkerDetailDetailLstModel> _DetailLst = new List<AgentMarkerDetailDetailLstModel>();

        [JsonProperty(PropertyName = "markerType")]
        public string MarkerType { get; set; }

        [JsonProperty(PropertyName = "markerTypeTotIOUAmt")]
        public decimal MarkerTypeTotalIouAmt { get; set; }

        [JsonProperty(PropertyName = "detailList")]
        public List<AgentMarkerDetailDetailLstModel> DetailLst { get { return _DetailLst; } set { _DetailLst = value; } }
    }

    public class AgentMarkerDetailDetailLstModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CurDateTime { get; set; }

        [JsonProperty(PropertyName = "isExpired")]
        public string IsExpired { get; set; }

        [JsonProperty(PropertyName = "borrower")]
        public string Borrower { get; set; }

        [JsonProperty(PropertyName = "IOUType")]
        public string IouType { get; set; }

        [JsonProperty(PropertyName = "outstanding")]
        public decimal Outstanding { get; set; }

        [JsonProperty(PropertyName = "penalty")]
        public decimal Penalty { get; set; }

        [JsonProperty(PropertyName = "IOUAmt")]
        public decimal IouAmount { get; set; }

        [JsonProperty(PropertyName = "passedDays")]
        public int PassedDays { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "creditDays")]
        public int CreditDays { get; set; }

        [JsonProperty(PropertyName = "expiryDate")]
        public DateTime ExpiryDate { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }

        [JsonProperty(PropertyName = "updByCName")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }
    }
}