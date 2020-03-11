using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerReserveLstRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "poker_reserve_list")]
        public List<PokerReserveItem> wLst { get; set; }

        public class PokerReserveItem {

            [JsonProperty(PropertyName = "poker_reserve_rid")]
            public long? PokerReserveRID { get; set; }

            [JsonProperty(PropertyName = "game_type")]
            public string GameType { get; set; }

            [JsonProperty(PropertyName = "poker_agent_roll_rid")]
            public long? PokerAgentRollRID { get; set; }

            [JsonProperty(PropertyName = "agent_code_in")]
            public string AgentCodeIn { get; set; }

            [JsonProperty(PropertyName = "comp_no")]
            public int? CompNo { get; set; }

            [JsonProperty(PropertyName = "cage_id")]
            public string CageCodeIn { get; set; }

            [JsonProperty(PropertyName = "event_id")]
            public long? PokerTranRID { get; set; }

            [JsonProperty(PropertyName = "poker_date")]
            public DateTime? PokerDate { get; set; }

            [JsonProperty(PropertyName = "reserved_time")]
            public DateTime? ReservedDT { get; set; }

            [JsonProperty(PropertyName = "reserved_count")]
            public int? ReservedCount { get; set; }

            [JsonProperty(PropertyName = "join_state")]
            public string RecStage { get; set; }

            [JsonProperty(PropertyName = "created_at")]
            public DateTime? CrtTimestamp { get; set; }

            [JsonProperty(PropertyName = "updated_cname")]
            public string UpdByCName { get; set; }

            [JsonProperty(PropertyName = "updated_at")]
            public DateTime? UptDT { get; set; }

            [JsonProperty(PropertyName = "cust_photo")]
            public string CustPhoto { get; set; }

            [JsonProperty(PropertyName = "cust_nick_name")]
            public string CustNickName { get; set; }
        }
    }
}
