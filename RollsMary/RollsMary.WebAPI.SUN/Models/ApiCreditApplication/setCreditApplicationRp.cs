using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    public class SetCreditApplicationRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public ResultDataModel CreditApplicationResult { get; set; }
    }
}