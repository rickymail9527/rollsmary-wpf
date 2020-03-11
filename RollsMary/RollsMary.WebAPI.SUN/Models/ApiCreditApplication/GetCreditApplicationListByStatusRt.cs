using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    [Validator(typeof(GetCreditApplicationListByStatusRtValidator))]
    public class GetCreditApplicationListByStatusRt
    {
        [JsonProperty("userID")]
        public long UserID { get; set; }
        [JsonProperty("creditType")]
        public string CreditType { get; set; }
        [JsonProperty("recStatusKeys")]
        public List<CreditApplicationStatus> RecStatusKeys { get; set; }
        [JsonProperty("keywords")]
        public string Keywords { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }
    }
}