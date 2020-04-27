using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    public class SetAgentProfileHoldChipTranRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "holdType")]
        public string HoldType { get; set; }

        [JsonProperty(PropertyName = "expiryType")]
        public string ExpiryType { get; set; }

        [JsonProperty(PropertyName = "expiryDate")]
        public DateTime ExpiryDate { get; set; }

        [JsonProperty(PropertyName = "holdChipAmt")]
        public decimal HoldChipAmt { get; set; }
    }
}