using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.Agent;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    [Validator(typeof(SetDocumentsRtValidator))]
    public class SetDocumentsRt {
        [JsonProperty("agentRowID")]
        public long AgentRowID { get; set; }
        [JsonProperty("fileInfoList")]
        public List<FileInfoRt> FileInfoList { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}