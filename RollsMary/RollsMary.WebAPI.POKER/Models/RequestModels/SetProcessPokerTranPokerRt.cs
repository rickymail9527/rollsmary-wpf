using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {


    public class SetProcessPokerTranPokerRt {

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "event_group_id")]
        public string CompetitionRID { get; set; }

        [JsonProperty(PropertyName = "room_id")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "table_id")]
        public long TableRID { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "event_date")]
        public DateTime? PokerDate { get; set; }

        [JsonProperty(PropertyName = "started_at")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "ended_at")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "buy_in")]
        public Decimal MinCapital { get; set; }

        [JsonProperty(PropertyName = "entry_fee")]
        public Decimal EntryFee { get; set; }

        [JsonProperty(PropertyName = "sml_blind")]
        public Decimal SmallBlind { get; set; }

        [JsonProperty(PropertyName = "big_blind")]
        public Decimal BigBlind { get; set; }

        [JsonProperty(PropertyName = "min_player")]
        public int MinPlayer { get; set; }

        [JsonProperty(PropertyName = "max_player")]
        public int MaxPlayer { get; set; }

        [JsonProperty(PropertyName = "state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "finished")]
        public string RecStage2 { get; set; }

        [JsonProperty(PropertyName = "event_cd")]
        public string GameType { get; set; }

        [JsonProperty(PropertyName = "join_mode")]
        public string PrivacyJoin { get; set; }

        [JsonProperty(PropertyName = "data_sec_mode")]
        public string PrivacyView { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "table_type")]
        public string TableType { get; set; }

        [JsonProperty(PropertyName = "player_lst")]
        public List<SetProcessPokerTranPlayerItem> PokerTranPlayer { get; set; }

    }

    public class SetProcessPokerTranPokerItem {

        public string PokaiAppRID { get; set; }
        public string CompetitionRID { get; set; }
        public string CageCodeIn { get; set; }
        public long TableRID { get; set; }
        public string CurrCode { get; set; }
        public DateTime? PokerDate { get; set; }
        public DateTime? StartDT { get; set; }
        public DateTime? EndDT { get; set; }
        public Decimal MinCapital { get; set; }
        public Decimal EntryFee { get; set; }
        public Decimal SmallBlind { get; set; }
        public Decimal BigBlind { get; set; }
        public int MinPlayer { get; set; }
        public int MaxPlayer { get; set; }
        public string RecStage { get; set; }
        public string GameType { get; set; }
        public string PrivacyJoin { get; set; }
        public string PrivacyView { get; set; }
        public DateTime? CrtTimestamp { get; set; }
        public DateTime? UpdDT { get; set; }
        public string TableType { get; set; }
    }

    public class SetProcessPokerTranPlayerItem {
        public ApiPokerMapping __mappings = new ApiPokerMapping();

        [JsonProperty(PropertyName = "player_id")]
        public string PokaiAppPlayerRID { get; set; }

        [JsonProperty(PropertyName = "rxagentcodein")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "in_time")]
        public DateTime? StartDateTime { get; set; }

        [JsonProperty(PropertyName = "out_time")]
        public DateTime? EndDateTime { get; set; }

        public string __recStage = string.Empty;

        [JsonProperty(PropertyName = "join_state")]
        public string RecStage {
            get { return __recStage; }
            set {
                __recStage = value;
                __recStage = Convert.ToString(__mappings.ReturnToSunerpOption("RecStage", RecStage, "PokerTranAgent"));
            }
        }

        public char? __isOwner;
        [JsonProperty(PropertyName = "is_host")]
        public char? IsOwner {
            get { return __isOwner; }
            set {
                __isOwner = value;
                __isOwner = Convert.ToChar(__mappings.ReturnToSunerpOption("IsOwner", IsOwner.ToString(), "PokerTranAgent"));
            }
        }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UpdDT { get; set; }


        public string __sysRemark = "";
        [JsonProperty(PropertyName = "sys_remark")]
        public string SysRemark {
            get { return __sysRemark; }
            set {
                __sysRemark = "";
            }
        }
    }
}
