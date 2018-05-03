using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace Rollsmary.WebAPI.Lyncson.Models {
    [DataContract]
    public class LyncsonReportUploadRt {
        [JsonProperty(PropertyName = "LycnsonReportId")]
        public long wReportID { get; set; }
        [JsonProperty(PropertyName = "RollsmaryReportId")]
        public long wRowID { get; set; }
        [JsonProperty(PropertyName = "FileData")]
        public string wfile { get; set; }
        [JsonProperty(PropertyName = "FileName")]
        public string wDocName { get; set; }

    }
}