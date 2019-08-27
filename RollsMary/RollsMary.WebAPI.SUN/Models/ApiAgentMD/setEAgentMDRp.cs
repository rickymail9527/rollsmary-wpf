using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class SetEAgentMDRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public ResultDataModel AgentMDResult { get; set; }
    }
}