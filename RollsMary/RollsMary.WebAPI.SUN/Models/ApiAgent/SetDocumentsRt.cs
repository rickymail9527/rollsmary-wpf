using FluentValidation.Attributes;
using MultipartDataMediaFormatter.Infrastructure;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.Agent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    [Validator(typeof(SetDocumentsRtValidator))]
    public class SetDocumentsRt
    {
        [JsonProperty("agentRowID")]
        public long AgentRowID { get; set; }
        [JsonProperty("fileList")]
        public List<HttpFile> FileList { get; set; }
        [JsonProperty("rowIDList")]
        public long[] RowIDList { get; set; }
        [JsonProperty("typeList")]
        public string[] TypeList { get; set; }
        [JsonProperty("descList")]
        public string[] DescList { get; set; }
        [JsonProperty("recordStatusList")]
        public RecordStatus[] RecordStatusList { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}