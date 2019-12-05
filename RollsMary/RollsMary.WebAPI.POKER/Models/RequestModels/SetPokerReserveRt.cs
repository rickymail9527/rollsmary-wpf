using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class SetPokerReserveLstRt {
        [JsonProperty(PropertyName = "poker_reserve_list")]
        public List<SetPokerReserveRt> PokeReserveLst { get; set; }
    }

    public class SetPokerReserveRt {

        [JsonProperty(PropertyName = "poker_reserve_rid")]
        public long? PokerReserveRID { get; set; }

        [JsonProperty(PropertyName = "event_cd")]
        public string GameType { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cage_id")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "poker_date")]
        public DateTime? PokerDate { get; set; }

        [JsonProperty(PropertyName = "reserved_time")]
        public DateTime? ReservedDT { get; set; }

        [JsonProperty(PropertyName = "reserved_count")]
        public int? ReservedCount { get; set; }

        [JsonProperty(PropertyName = "rec_stage")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "cust_photo")]
        public string CustPhoto { get; set; }

        [JsonProperty(PropertyName = "cust_nick_name")]
        public string CustNickName { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "is_insert_invite")]
        public string IsInsertInvite { get; set; }

        [JsonProperty(PropertyName = "created_by")]
        public long? CrtBy { get; set; }

        [JsonProperty(PropertyName = "updated_by")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UptDT { get; set; }

        [JsonProperty(PropertyName = "record_state")]
        public string RecordState { get; set; }
    }
}
