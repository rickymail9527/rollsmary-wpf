using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    [Validator(typeof(GetNonStandardLossNoticeRtValidator))]
    public class GetNonStandardLossNoticeRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("usrRID")]
        public long UsrRID { get; set; }
    }
}