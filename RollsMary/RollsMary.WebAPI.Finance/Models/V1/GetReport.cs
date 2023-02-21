using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReportRp {
        [JsonProperty(PropertyName = "rtnArr")]
        public byte[] RtnArr { get; set; }
    }
}