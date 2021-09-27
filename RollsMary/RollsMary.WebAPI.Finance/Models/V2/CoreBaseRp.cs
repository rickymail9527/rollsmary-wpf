using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class CoreBaseRp {
        [JsonProperty(PropertyName = "requestTime")]
        public DateTime requestTime { get; set; }

        [JsonProperty(PropertyName = "errCode")]
        public string ErrCode { get; set; }

        [JsonProperty(PropertyName = "errMsg")]
        public string ErrMsg { get; set; }

        [JsonProperty(PropertyName = "traceId")]
        public string TraceId { get; set; }
    }

    public class CoreBaseResult {
        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }

        [JsonProperty(PropertyName = "totalCount")]
        public int TotalCount { get; set; }

        [JsonProperty(PropertyName = "baseRp")]
        public CoreBaseRp BaseRp { get; set; }

        [JsonProperty(PropertyName = "status")]
        public int Status { get; set; }
    }
}