using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels {
    public class GetGroupContact_ByAgentCodeInRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<GetGroupContact_ByAgentCodeInResult> result { get; set; }
    }
}