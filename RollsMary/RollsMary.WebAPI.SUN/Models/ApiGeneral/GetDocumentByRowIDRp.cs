using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    public class GetDocumentByRowIDRp : SUNCRMApiResponseBase
    {
        [JsonProperty("DocName")]
        public string wDocName { get; set; }
        [JsonProperty("FileData")]
        public string wFileData { get; set; }
    }
}