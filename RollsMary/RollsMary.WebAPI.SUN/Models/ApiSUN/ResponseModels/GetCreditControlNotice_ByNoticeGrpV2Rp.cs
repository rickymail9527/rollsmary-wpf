using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels {
    public class GetCreditControlNotice_ByNoticeGrpV2Rp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<SUN_GetCreditControlNotice_ByNoticeGrpV2Result> result { get; set; }

        [JsonProperty("RecordCount")]
        public int RecordCount { get; set; }
    }
}