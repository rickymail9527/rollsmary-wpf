using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    public class GetCreditApplicationTotalByStatusRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public List<GetCreditApplicationTotalItemRp> Result { get; set; }
    }
}