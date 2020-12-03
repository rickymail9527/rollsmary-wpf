using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels
{
    public class GetCreditControlNoticeDocument_ByRowIDRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public List<SUN_GetCreditControlNoticeDocument_ByRowIDResult> result { get; set; }
    }
}