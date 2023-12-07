using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    public class GetCreditControlContactPastResponseRp : SUNCRMApiResponseBase {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        [JsonProperty("result")]
        public List<GetCreditControlContactPastResponseItemRp> Result { get; set; }
    }
}