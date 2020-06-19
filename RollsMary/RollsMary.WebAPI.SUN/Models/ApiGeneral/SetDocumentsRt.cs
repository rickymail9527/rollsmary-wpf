using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.General;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    [Validator(typeof(SetDocumentsRtValidator))]
    public class SetDocumentsRt {
        [JsonProperty("fileInfoList")]
        public List<FileInfoRt> FileInfoList { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
        [JsonIgnore]
        public OptionListKey? DocType { get; set; }
    }
}