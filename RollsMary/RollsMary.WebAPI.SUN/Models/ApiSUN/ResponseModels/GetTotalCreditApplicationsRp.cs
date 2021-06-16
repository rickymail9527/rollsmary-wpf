using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels {
    public class GetTotalCreditApplicationsRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<SUN_GetTotalCreditApplicationsResult> result { get; set; }
    }
}