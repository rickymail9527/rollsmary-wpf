using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerPlayerSummaryRt {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "from_date")]
        public DateTime? FromDT { get; set; }
    }
}