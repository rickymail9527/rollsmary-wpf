using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNVIP {
    public class SUNVIPApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }

    public class ResultDataModel {
        [JsonProperty(PropertyName = "rowid")]
        public long wRowid { get; set; }
    }


}