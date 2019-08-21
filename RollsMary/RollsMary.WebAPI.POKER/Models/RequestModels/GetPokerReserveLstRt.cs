using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerReserveLstRt {

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentcodeIn { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int? CompNo { get; set; }

        [JsonProperty(PropertyName = "cage_id")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "event_cd")]
        public string GameType { get; set; }

        [JsonProperty(PropertyName = "poker_date")]
        public DateTime? PokerDate { get; set; }
    }
}
