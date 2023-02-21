using System;
using System.Runtime.Serialization;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {

    public class GetReportMarkerSpecialRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public string pCompNo { get; set; }

        [JsonProperty(PropertyName = "returnType")]
        public string pReturnType { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

        [JsonProperty(PropertyName = "showOverdueOnly")]
        public string pShowOverdueOnly { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? pDate { get; set; }


        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string pRefNo { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime? pFDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime? pTDate { get; set; }

        [JsonProperty(PropertyName = "showNonSettle")]
        public string pShowNonSettle { get; set; }

        [JsonProperty(PropertyName = "operateRefNo")]
        public string pOperateRefNo { get; set; }

        [JsonProperty(PropertyName = "foreignTourNo")]
        public string pForeignTourNo { get; set; }

        [JsonProperty(PropertyName = "includeOthLineGrp")]
        public string pIncludeOthLineGrp { get; set; }

        [JsonProperty(PropertyName = "overDueDays")]
        public int pOverdueDays { get; set; }

        public GetReportMarkerSpecialRt() {
            this.pDate = DateTime.MinValue;
            this.pFDate = DateTime.MinValue;
            this.pTDate = DateTime.MaxValue;
        }
    }
}