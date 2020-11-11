using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetPenaltyDetailRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }
    }

    public class GetPenaltyDetailRp {
        private List<PenaltySummaryModel> _Lst = new List<PenaltySummaryModel>();

        [JsonProperty(PropertyName = "totAmt")]
        public decimal? wTotalAmount { get; set; }

        [JsonProperty(PropertyName = "totPenaltyAmt")]
        public decimal? wTotalPenaltyAmt { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<PenaltySummaryModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class PenaltySummaryModel {

        //[JsonProperty(PropertyName = "trantypeTT")]
        //public string wType_TT { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wCurDateTime { get; set; }

        [JsonProperty(PropertyName = "borrower")]
        public string wBorrowerCName { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string wRefNo { get; set; }

        //[JsonProperty(PropertyName = "currCodeTT")]
        //public string wCurrCode_TT { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "penaltyAmt")]
        public decimal wPenaltyAmt { get; set; }

        [JsonProperty(PropertyName = "penaltyDate")]
        public DateTime? wPenaltyStartDate { get; set; }

    }

}