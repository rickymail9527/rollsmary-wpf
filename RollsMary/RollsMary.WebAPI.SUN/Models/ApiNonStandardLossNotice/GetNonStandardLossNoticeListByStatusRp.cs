using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    public class GetNonStandardLossNoticeListByStatusRp : SUNCRMApiResponseBase {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        [JsonProperty("result")]
        public List<GetNonStandardLossNoticeListItemRp> Result { get; set; }
    }
}