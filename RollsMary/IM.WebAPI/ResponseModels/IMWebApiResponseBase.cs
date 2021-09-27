using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace IM.WebAPI.ResponseModels {
    public class IMWebApiResponseBase {
        [JsonProperty(PropertyName = "code")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "success")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }
    }
}