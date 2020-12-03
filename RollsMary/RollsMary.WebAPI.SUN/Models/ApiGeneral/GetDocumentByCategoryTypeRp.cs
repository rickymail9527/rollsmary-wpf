using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    public class GetDocumentByCategoryTypeRp
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("docName")]
        public string wDocName { get; set; }
        [JsonProperty("type")]
        public string wType { get; set; }
        [JsonProperty("desc")]
        public string wDesc { get; set; }
        [JsonProperty("status")]
        public char wStatus { get; set; }
        [JsonProperty("updBy")]
        public System.Nullable<long> wUpdBy { get; set; }
        [JsonProperty("updDt")]
        public System.Nullable<System.DateTime> wUpdDt { get; set; }
        [JsonProperty("updByCName")]
        public string wUpdByCName { get; set; }
    }
}