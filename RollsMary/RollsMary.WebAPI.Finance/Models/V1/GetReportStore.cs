using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReportStoreRt {

        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime? pDateFrom { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime? pDateTo { get; set; }

        [JsonProperty(PropertyName = "returnType")]
        public string pReturnType { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }

        public GetReportStoreRt() {
            this.pDateFrom = DateTime.MinValue;
            this.pDateTo = DateTime.MinValue;
            this.pCompNo = 0;
        }
    }

}