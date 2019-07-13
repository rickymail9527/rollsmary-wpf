using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetPokerAddCapitalRequestRt {
        [JsonProperty(PropertyName = "capital_type")]
        public string CapitalType { get; set; }

        [JsonProperty(PropertyName = "poker_tran_rid")]
        public long? PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "join_state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "capital_amt")]
        public decimal? CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "capital_m_amt")]
        public decimal? CapitalMAmt { get; set; }

        [JsonProperty(PropertyName = "capital_cash_amt")]
        public decimal? CapitalCashAmt { get; set; }

        [JsonProperty(PropertyName = "buy_poker_amt")]
        public decimal? BuyPokerAmt { get; set; }

        [JsonProperty(PropertyName = "comp_comm_rate")]
        public decimal? CompCommRate { get; set; }

        [JsonProperty(PropertyName = "agent_comm_rate")]
        public decimal? AgentCommRate { get; set; }

        [JsonProperty(PropertyName = "user_action_code")]
        public string ActionCode { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }

        [JsonProperty(PropertyName = "balance_chip_amt")]
        public decimal InsBalanceChipAmt { get; set; }

        [JsonProperty(PropertyName = "player_ivr")]
        public string IVRPWD { get; set; }

        [JsonProperty(PropertyName = "is_ivr")]
        public string HasIVR { get; set; }


        [JsonProperty(PropertyName = "encrypted")]
        public bool Encryped { get; set; }

        [JsonProperty(PropertyName = "chip_amt")]
        public decimal ChipAmt { get; set; }

    }
}
