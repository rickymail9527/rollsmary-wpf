using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.General;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    [Validator(typeof(GetDocumentListRtValidator))]
    public class GetDocumentListRt {
        [JsonProperty("typeList")]
        public string[] TypeList { get; set; }
        [JsonProperty("statusList")]
        public DocumentStatus[] StatusList { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }
        [JsonIgnore]
        public OptionListKey? DocType { get; set; }
    }
}