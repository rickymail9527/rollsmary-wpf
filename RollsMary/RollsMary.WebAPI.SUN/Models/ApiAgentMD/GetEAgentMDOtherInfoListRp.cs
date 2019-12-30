using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDOtherInfoListRp : SUNCRMApiResponseBase
    {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        public List<GetEAgentMDOtherInfoRp> Result { get; set; }
    }
}