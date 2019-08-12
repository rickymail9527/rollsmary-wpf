using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    public class GetOptionListRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public Dictionary<OptionListKey, List<OptionView>> Result { get; set; }
    }
}