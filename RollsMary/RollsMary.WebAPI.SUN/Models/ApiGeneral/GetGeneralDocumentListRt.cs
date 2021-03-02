using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.General;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    [Validator(typeof(GetGeneralDocumentListRtValidator))]
    public class GetGeneralDocumentListRt : GetDocumentListRt {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
    }
}