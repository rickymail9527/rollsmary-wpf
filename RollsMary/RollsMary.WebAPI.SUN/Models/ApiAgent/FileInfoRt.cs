using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class FileInfoRt
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("type")]
        public string Type { get; set; }
        [JsonProperty("desc")]
        public string Desc { get; set; }
        [JsonProperty("recordStatus")]
        public RecordStatus RecordStatus { get; set; }
        [JsonProperty("file")]
        public string File { get; set; }
        [JsonProperty("fileName")]
        public string FileName { get; set; }
    }
}