using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetProcessPokerReserveRt {
        [JsonProperty(PropertyName = "poker_reserve_rid")]
        public long? PokerReserveRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "join_state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "user_action_code")]
        public string ActionCode { get; set; }

        [JsonProperty(PropertyName = "player_ivr")]
        public string IVRPWD { get; set; }

        [JsonProperty(PropertyName = "updated_by")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "is_ivr")]
        public string HasIVR { get; set; }

    }


}
