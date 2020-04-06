using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels
{
    public class GetCreditControlFollowReportByAgentCodeInRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public List<SUN_GetCreditControlFollowReportByAgentCodeInResult> result { get; set; }
    }
}