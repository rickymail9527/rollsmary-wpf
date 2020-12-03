using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    [Validator(typeof(GetNonStandardLossNoticeListByStatusRtValidator))]
    public class GetNonStandardLossNoticeListByStatusRt {
        [JsonProperty("usrRID")]
        public long UsrRID { get; set; }
        [JsonProperty("recTypeKeys")]
        public List<string> RecTypeKeys { get; set; }
        [JsonProperty("recStatusKeys")]
        public List<char> RecStatusKeys { get; set; }
        [JsonProperty("keywords")]
        public string Keywords { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }
    }
}