using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetFreezeMarkerDtlRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

    }

    public class GetFreezeMarkerDtlRp {
        private List<FreezeMarkerDetailDataLstModel> _DataLst = new List<FreezeMarkerDetailDataLstModel>();

        [JsonProperty(PropertyName = "totFreezeAmt")]
        public decimal TotalFreezeAmount { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<FreezeMarkerDetailDataLstModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class FreezeMarkerDetailDataLstModel {
        private List<FreezeMarkerDetailDetailLstModel> _DetailLst = new List<FreezeMarkerDetailDetailLstModel>();

        [JsonProperty(PropertyName = "markerType")]
        public string MarkerType { get; set; }

        [JsonProperty(PropertyName = "markerTypeTotFreezeAmt")]
        public decimal MarkerTypeTotalFreezeAmt { get; set; }

        [JsonProperty(PropertyName = "detailList")]
        public List<FreezeMarkerDetailDetailLstModel> DetailLst { get { return _DetailLst; } set { _DetailLst = value; } }
    }

    public class FreezeMarkerDetailDetailLstModel {
        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "freezeDate")]
        public DateTime FreezeDate { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "IOUType")]
        public string IouType { get; set; }

        [JsonProperty(PropertyName = "freezeAmt")]
        public decimal FreezeAmount { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }
    }

}