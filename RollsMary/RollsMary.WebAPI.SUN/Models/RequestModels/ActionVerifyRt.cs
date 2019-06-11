using Newtonsoft.Json;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels {
    [DataContract]
    public class ActionVerifyRt {
        [JsonProperty(PropertyName = "guid")]
        public string wGuid { get; set; }

        [JsonProperty(PropertyName = "request_rid")]
        public long wRequestRid { get; set; }

        [JsonProperty(PropertyName = "result")]
        public string wResult { get; set; }
    }
}