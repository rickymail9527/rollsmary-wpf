using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSummaryTotalInHKDRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

 public class GetAgentSummaryTotalInHKDRp {
        [JsonProperty(PropertyName = "totIOUHKD")]
        public decimal TotalIOUHKD { get; set; }

        [JsonProperty(PropertyName = "totCapitalHKD")]
        public decimal TotalCapitalHKD { get; set; }

        [JsonProperty(PropertyName = "totStoreCashChipHKD")]
        public decimal TotalStoreCashChipHKD { get; set; }

        [JsonProperty(PropertyName = "totRollingHKDCurMth")]
        public decimal TotalRollingHKDCurMth { get; set; }

        [JsonProperty(PropertyName = "totRollingHKDLastMth")]
        public decimal TotalRollingHKDLastMth { get; set; }

        [JsonProperty(PropertyName = "totWinLossHKDCurMth")]
        public decimal TotalWinLossHKDCurMth { get; set; }

        [JsonProperty(PropertyName = "totWinLossHKDLastMth")]
        public decimal TotalWinLossHKDLastMth { get; set; }

        [JsonProperty(PropertyName = "totExpenseHKDCurMth")]
        public decimal TotalExpenseHKDCurMth { get; set; }
    }
}