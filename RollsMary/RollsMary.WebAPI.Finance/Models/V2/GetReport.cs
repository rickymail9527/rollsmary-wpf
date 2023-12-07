using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetReportRp {

        [JsonProperty(PropertyName = "rtnArr")]
        public byte[] RtnArr { get; set; }

        [JsonProperty(PropertyName = "pageCount")]
        public int? PageCount { get; set; }

    }
}