using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    [Validator(typeof(GetCreditApplicationRtValidator))]
    public class GetCreditApplicationRt
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("userID")]
        public long UserID { get; set; }
    }
}