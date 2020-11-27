using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReferrerInterestDetailRt {
        [JsonProperty(PropertyName = "referrerID")]
        public string pReferrerID { get; set; }
    }

    public class GetReferrerInterestDetailRp {
        private List<ReferrerInterestDetailDataLstModel> _DataLst = new List<ReferrerInterestDetailDataLstModel>();

        [JsonProperty(PropertyName = "totInterestHKDCurMth")]
        public decimal? TotalInterestHKDCurMth { get; set; }

        [JsonProperty(PropertyName = "totInterestHKDLastMth")]
        public decimal? TotalInterestHKDLastMth { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<ReferrerInterestDetailDataLstModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class ReferrerInterestDetailDataLstModel {
        private List<ReferrerInterestDetailSubLstModel> _DetailLst = new List<ReferrerInterestDetailSubLstModel>();

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "totInterestCurMth")]
        public decimal? TotInterestCurMth { get; set; }

        [JsonProperty(PropertyName = "totInterestLastMth")]
        public decimal? TotInterestLastMth { get; set; }

        [JsonProperty(PropertyName = "detailList")]
        public List<ReferrerInterestDetailSubLstModel> DetailLst { get { return _DetailLst; } set { _DetailLst = value; } }
    }

    public class ReferrerInterestDetailSubLstModel {
        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string CName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "interestCurMth")]
        public decimal InterestCurMth { get; set; }

        [JsonProperty(PropertyName = "interestLastMth")]
        public decimal InterestLastMth { get; set; }


    }

}