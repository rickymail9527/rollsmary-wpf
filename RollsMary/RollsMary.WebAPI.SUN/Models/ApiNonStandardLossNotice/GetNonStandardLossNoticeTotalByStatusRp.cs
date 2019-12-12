using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    public class GetNonStandardLossNoticeTotalByStatusRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<GetNonStandardLossNoticeTotalItemRp> Result { get; set; }
    }
}