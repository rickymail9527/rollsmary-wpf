using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetPokerInsTranDtlRt {
        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        //[JsonProperty(PropertyName = "poker_ins_tran_dtl_rid")]
        //public long? PokerInsTranDtlRID { get; set; }

        //[JsonProperty(PropertyName = "poker_ins_tran_rid")]
        //public long? PokerInsTranRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "record_type")]
        public string RecType { get; set; }

        [JsonProperty(PropertyName = "insurance_amt")]
        public decimal? InsuranceAmt { get; set; }

        [JsonProperty(PropertyName = "insurance_rate")]
        public decimal? InsuranceRate { get; set; }

        [JsonProperty(PropertyName = "outs")]
        public int Outs { get; set; }

        [JsonProperty(PropertyName = "is_compensate")]
        public string IsCompensate { get; set; }

        //[JsonProperty(PropertyName = "insurance_winloss")]
        //public decimal? InsuranceWinLoss { get; set; }

        [JsonProperty(PropertyName = "user_action_code")]
        public string ActionCode { get; set; }

        [JsonProperty(PropertyName = "record_state")]
        public string RecordState { get; set; }

    }
}
