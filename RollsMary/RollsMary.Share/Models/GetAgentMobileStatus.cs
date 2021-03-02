using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.Share.Models {
    public class GetAgentMobileStatus {
        [JsonProperty(PropertyName = "has_mapped")]
        public string has_mapped { get; set; }

        [JsonProperty(PropertyName = "data")]
        public List<CheckAgentIVRResultDtlModel> data { get; set; } //json格式
    }
}
