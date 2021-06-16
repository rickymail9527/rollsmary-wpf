using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class GetTelebetTranInfoRt {
        [JsonProperty(PropertyName = "sessionID")]
        public long pSessionID { get; set; }

        [JsonProperty(PropertyName = "version")]
        public string pVersion { get; set; }
    }
}