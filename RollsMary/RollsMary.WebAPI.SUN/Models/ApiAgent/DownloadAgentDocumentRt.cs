using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.Agent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    [Validator(typeof(DownloadAgentDocumentRtValidator))]
    public class DownloadAgentDocumentRt
    {
        [JsonProperty("agentRowID")]
        public long AgentRowID { get; set; }
        [JsonProperty("rowID")]
        public long RowID { get; set; }
    }
}