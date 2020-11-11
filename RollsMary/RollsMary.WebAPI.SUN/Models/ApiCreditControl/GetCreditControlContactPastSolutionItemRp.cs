using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetCreditControlContactPastSolutionItemRp {
        [JsonProperty("rowNum")]
        public System.Nullable<long> RowNum { get; set; }
        [JsonProperty("solutionDate")]
        public System.Nullable<System.DateTime> SolutionDate { get; set; }
        [JsonProperty("solution")]
        public string Solution { get; set; }
        [JsonProperty("solutionStatus")]
        public string SolutionStatus { get; set; }
        [JsonProperty("targetRtnAmt")]
        public System.Nullable<decimal> TargetRtnAmt { get; set; }
        [JsonProperty("targetPenaltyRtnAmt")]
        public System.Nullable<decimal> TargetPenaltyRtnAmt { get; set; }
        [JsonProperty("overdueAmt")]
        public System.Nullable<decimal> OverdueAmt { get; set; }
        [JsonProperty("realRtnAmt")]
        public System.Nullable<decimal> RealRtnAmt { get; set; }
        [JsonProperty("realPenaltyRtnAmt")]
        public System.Nullable<decimal> RealPenaltyRtnAmt { get; set; }
        [JsonProperty("startDate")]
        public System.Nullable<System.DateTime> StartDate { get; set; }
        [JsonProperty("endDate")]
        public System.Nullable<System.DateTime> EndDate { get; set; }
        [JsonProperty("postpone")]
        public System.Nullable<int> Postpone { get; set; }
        [JsonProperty("solutionStatusTitle")]
        public string SolutionStatusTitle { get; set; }
    }
}