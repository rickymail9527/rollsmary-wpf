using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentMarkerSummaryRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

    }

    public class GetAgentMarkerSummaryRp {
        private List<AgentSummaryIOUModel> _Lst = new List<AgentSummaryIOUModel>();

        [JsonProperty(PropertyName = "totMarker")]
        public decimal?  wTotalMarkerinHKD { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentSummaryIOUModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentSummaryIOUModel {

        [JsonProperty(PropertyName = "currCodeTT")]
        public string currency_code_TT { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string currency_code { get; set; }

        [JsonProperty(PropertyName = "creditTot")]
        public decimal credit_total { get; set; }

        [JsonProperty(PropertyName = "credit")]
        public decimal credit { get; set; }

        [JsonProperty(PropertyName = "creditOperate")]
        public decimal credit_operate { get; set; }

        [JsonProperty(PropertyName = "creditForeign")]
        public decimal credit_foreign { get; set; }

        [JsonProperty(PropertyName = "creditCapital")]
        public decimal credit_capital { get; set; }

        [JsonProperty(PropertyName = "creditMthinterest")]
        public decimal credit_mthinterest { get; set; }

        [JsonProperty(PropertyName = "creditMastercasino")]
        public decimal credit_mastercasino { get; set; }

        [JsonProperty(PropertyName = "creditCashloan")]
        public decimal credit_cashloan { get; set; }

        [JsonProperty(PropertyName = "markerTot")]
        public decimal marker_total { get; set; }

        [JsonProperty(PropertyName = "marker")]
        public decimal marker { get; set; }

        [JsonProperty(PropertyName = "markerUnder")]
        public decimal marker_under { get; set; }

        [JsonProperty(PropertyName = "markerOverdueTot")]
        public decimal marker_overdue_total { get; set; }

        [JsonProperty(PropertyName = "markerOverdue")]
        public decimal marker_overdue { get; set; }

        [JsonProperty(PropertyName = "markerOverdueUnder")]
        public decimal marker_overdue_under { get; set; }

        [JsonProperty(PropertyName = "penaltyInterestTot")]
        public decimal penalty_interest_total { get; set; }

        [JsonProperty(PropertyName = "penaltyInterest")]
        public decimal penalty_interest { get; set; }

        [JsonProperty(PropertyName = "penaltyInterestUnder")]
        public decimal penalty_interest_under { get; set; }

        [JsonProperty(PropertyName = "freezeMarkerTot")]
        public decimal freeze_marker_total { get; set; }

        [JsonProperty(PropertyName = "freezeMarkerSelf")]
        public decimal freeze_marker_self { get; set; }

        [JsonProperty(PropertyName = "freezeMarkerSub")]
        public decimal freeze_marker_sub { get; set; }

        [JsonProperty(PropertyName = "freezePenaltyTot")]
        public decimal freeze_penalty_total { get; set; }

        [JsonProperty(PropertyName = "freezePenalty")]
        public decimal freeze_penalty { get; set; }

        [JsonProperty(PropertyName = "freezePenaltySub")]
        public decimal freeze_penalty_sub { get; set; }

    }

}