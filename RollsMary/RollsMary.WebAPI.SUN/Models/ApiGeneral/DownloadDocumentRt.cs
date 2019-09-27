using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.General;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    [Validator(typeof(DownloadDocumentRtValidator))]
    public class DownloadDocumentRt
    {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
        [JsonProperty("rowID")]
        public long RowID { get; set; }
    }
}