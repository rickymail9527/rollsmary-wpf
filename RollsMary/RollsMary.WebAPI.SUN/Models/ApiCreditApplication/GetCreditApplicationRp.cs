using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    public class GetCreditApplicationRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public GetCreditApplicationResultRp Result { get; set; }
    }
}