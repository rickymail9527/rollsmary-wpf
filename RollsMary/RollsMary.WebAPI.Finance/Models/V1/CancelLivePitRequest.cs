using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class CancelLivePitRequestRt {
        [JsonProperty(PropertyName = "uuid")]
        public string pUUID { get; set; }

    }

    public class CancelLivePitRequestRp {
        
    }
}