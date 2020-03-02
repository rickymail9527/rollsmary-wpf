using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    public class SetNonStandardLossNoticeRp : SUNCRMApiResponseBase {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        [JsonProperty("result")]
        public List<long?> RowIDList { get; set; }
    }
}