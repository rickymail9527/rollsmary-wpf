using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels
{
    public class GetCreditControlNoticeAndApproverLst_ByRowIDRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public List<SUN_GetCreditControlNoticeAndApproverLst_ByRowIDResult> result { get; set; }
    }
}