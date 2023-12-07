using Newtonsoft.Json;
using System;
namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetCreditControlItemRp {

        [JsonProperty("crtTimestamp")]
        public DateTime? CrtTimestamp { get; set; }
        [JsonProperty("crtBy")]
        public long CrtBy { get; set; }
        [JsonProperty("remark")]
        public string Remark { get; set; }
        [JsonProperty("summary")]
        public string Summary { get; set; }
    }
}