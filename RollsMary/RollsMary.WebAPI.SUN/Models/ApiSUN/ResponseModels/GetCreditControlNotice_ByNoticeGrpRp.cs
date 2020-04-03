using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels {
    public class GetCreditControlNotice_ByNoticeGrpRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<SUN_GetCreditControlNotice_ByNoticeGrpResult> result { get; set; }

        [JsonProperty("RecordCount")]
        public int RecordCount { get; set; }
    }
}