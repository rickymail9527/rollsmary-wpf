using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    public class GetCreditControlAssetByAgentCodeInRp : SUNCRMApiResponseBase {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        [JsonProperty("result")]
        public List<GetCreditControlAssetByAgentCodeInItemRp> Result { get; set; }
    }
}