using Newtonsoft.Json;
using System;

namespace RollsMary.Queue.Model.Api.RequestModels {
    public class ZoneDayCutOffRt {
        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }

        [JsonProperty(PropertyName = "settleMonth")]
        public string settleMonth { get; set; }

        [JsonProperty(PropertyName = "settleDay")]
        public string settleDay { get; set; }

        [JsonProperty(PropertyName = "cageStartTime")]
        public DateTime cageStartTime { get; set; }
    }
}
