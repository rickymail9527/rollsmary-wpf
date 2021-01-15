using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReferrerSummaryTotInHKDRt {
        [JsonProperty(PropertyName = "referrerID")]
        public string pReferrerID { get; set; }
    }

 public class GetReferrerSummaryTotInHKDRp {
        [JsonProperty(PropertyName = "totStoreCashChipHKD")]
        public decimal TotalStoreCashChipHKD { get; set; }

        [JsonProperty(PropertyName = "totInterestHKDCurMth")]
        public decimal TotalInterestHKDCurMth { get; set; }

        [JsonProperty(PropertyName = "totInterestHKDLastMth")]
        public decimal TotalInterestHKDLastMth { get; set; }

        [JsonProperty(PropertyName = "totPointsHKD")]
        public decimal TotalPointsHKD { get; set; }

        [JsonProperty(PropertyName = "totExpenseHKD")]
        public decimal TotalExpenseHKD { get; set; }

    }
}