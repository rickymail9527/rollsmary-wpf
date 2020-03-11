using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models {

    #region Request Models 
    public class GetAgentProfileRt {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "search_key")]
        public string pSearchKey { get; set; }
    }

    public class GetTeamAgentListRt {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetPokerTranLstRt {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "cage_code_in")]
        public string pCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "from_poker_date")]
        public DateTime? pFromPokerDate { get; set; }

        [JsonProperty(PropertyName = "to_poker_date")]
        public DateTime? pToPokerDate { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; }
    }

    public class GetPokerTranAgentLstRt {
        [JsonProperty(PropertyName = "table_rid")]
        public long TableCodeIn { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cage_id")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "show_leave_player")]
        public bool? ShowLeavePlayer { get; set; }

        [JsonProperty(PropertyName = "show_reserve_player")]
        public bool? ShowReservePlayer { get; set; }
    }

    public class GetPokerTranDtlRt {
        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }
        [JsonProperty(PropertyName = "show_reserve_player")]
        public bool? ShowReservePlayer { get; set; }
    }


    #endregion

    #region Response Models 
    public class GetAgentProfileRp : PokerApiResponseBase {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "team_agent_code_in")]
        public string wTeamAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_type")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_code_old")]
        public string wAgentCode_old { get; set; }

        [JsonProperty(PropertyName = "agent_level")]
        public int wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "account_type_name")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_ename")]
        public string wEName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string wPokerNickName { get; set; }

        [JsonProperty(PropertyName = "sex")]
        public Char wSex { get; set; }

        [JsonProperty(PropertyName = "id_type")]
        public string wIDType { get; set; }

        [JsonProperty(PropertyName = "id_no")]
        public string wIDNo { get; set; }

        [JsonProperty(PropertyName = "birth_date")]
        public DateTime? wBirthDate { get; set; }

        [JsonProperty(PropertyName = "agent_create_datetime")]
        public DateTime? wCreateDate { get; set; }

        [JsonProperty(PropertyName = "agent_update_datetime")]
        public DateTime? wUpdDt { get; set; }

        [JsonProperty(PropertyName = "tel_list")]
        public List<TelItem> wTelList { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string wLang1 { get; set; }

        [JsonProperty(PropertyName = "is_activate_poker")]
        public char? wIsActivatePoker { get; set; }

        [JsonProperty(PropertyName = "photo")]
        public string wPhoto { get; set; }

    }

    public class GetTeamRp : PokerApiResponseBase {
        [JsonProperty(PropertyName = "team_list")]
        public List<TeamItem> wLst { get; set; }
    }


    public class GetTeamAgentListRp : PokerApiResponseBase {
        [JsonProperty(PropertyName = "team_agent_list")]
        public List<TeamAgentItem> wLst { get; set; }
    }

    public class GetPokerTranLstRp : PokerApiResponseBase {
        [JsonProperty(PropertyName = "poker_tran_list")]
        public List<PokerTranItem> wLst { get; set; }
    }

    //public class GetPokerTranAgentLstRp : PokerApiResponseBase {
    //    [JsonProperty(PropertyName = "poker_tran_agent_list")]
    //    public List<PokerTranAgentItem> wLst { get; set; }
    //}

    public class GetPokerTranDtlRp : PokerApiResponseBase {

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "event_group_id")]
        public string CompetitionRID { get; set; }

        [JsonProperty(PropertyName = "ref_no")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int? CompNo { get; set; }

        [JsonProperty(PropertyName = "comp_c_name")]
        public string CompCName { get; set; }

        [JsonProperty(PropertyName = "comp_e_name")]
        public string CompEName { get; set; }

        [JsonProperty(PropertyName = "cage_code_in")]
        public string CageCodeIn { get; set; }


        [JsonProperty(PropertyName = "rx_table_id")]
        public long TableID { get; set; }


        [JsonProperty(PropertyName = "table_name")]
        public string TableCName { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "event_date")]
        public DateTime? PokerDate { get; set; }
        [JsonProperty(PropertyName = "started_at")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "ended_at")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "big_blind")]
        public decimal BigBlind { get; set; }

        [JsonProperty(PropertyName = "small_blind")]
        public decimal SmallBlind { get; set; }

        [JsonProperty(PropertyName = "buy_in")]
        public decimal MinCapital { get; set; }

        [JsonProperty(PropertyName = "entry_fee")]
        public decimal EntryFee { get; set; }

        [JsonProperty(PropertyName = "state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "finished")]
        public string RecStage2 { get; set; }

        [JsonProperty(PropertyName = "min_player")]
        public int MinPlayer { get; set; }

        [JsonProperty(PropertyName = "max_player")]
        public int MaxPlayer { get; set; }

        [JsonProperty(PropertyName = "join_mode")]
        public string PrivacyJoin { get; set; }

        [JsonProperty(PropertyName = "data_sec_mode")]
        public string PrivacyView { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "created_cname")]
        public string CrtByCName { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "updated_cname")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "upd_dt")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "table_type")]
        public string TableType { get; set; }

        [JsonProperty(PropertyName = "game_type")]
        public string GameType { get; set; }

        [JsonProperty(PropertyName = "play_list")]
        public List<PokerTranAgentItem> PlayList { get; set; }

        [JsonProperty(PropertyName = "insurance_tran_list")]
        public List<PokerInsuranceTranItem> InsuranceTranList { get; set; }



    }
    #endregion

    #region Data Models
    public class PokerApiResponseBase {
        [JsonProperty(PropertyName = "msg_no")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "success")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "datetime")]
        public DateTime wDatetime { get; set; }
    }
    public class TelItem {

        [JsonProperty(PropertyName = "dial_code")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

    }

    public class TeamItem {

        [JsonProperty(PropertyName = "team_agent_code_in")]
        public string wTeamAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_ename")]
        public string wEName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string wPokerNickName { get; set; }

        [JsonProperty(PropertyName = "logo")]
        public string wPhoto { get; set; }

    }

    public class TeamAgentItem {

        [JsonProperty(PropertyName = "agent_code_in")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_ename")]
        public string wEName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string wPokerNickName { get; set; }

        [JsonProperty(PropertyName = "wAgentLevel")]
        public int wAgentLevel { get; set; }
    }

    public class PokerTranItem {

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "event_group_id")]
        public string CompetitionRID { get; set; }

        [JsonProperty(PropertyName = "ref_no")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "comp_c_name")]
        public string CompCName { get; set; }

        [JsonProperty(PropertyName = "comp_e_name")]
        public string CompEName { get; set; }

        [JsonProperty(PropertyName = "cage_code_in")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "time_zone")]
        public int? TimeZone { get; set; }

        [JsonProperty(PropertyName = "rx_table_id")]
        public long? TableRID { get; set; }

        [JsonProperty(PropertyName = "rx_location")]
        public string Location { get; set; }

        [JsonProperty(PropertyName = "table_name")]
        public string TableCName { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "event_date")]
        public DateTime? PokerDate { get; set; }

        [JsonProperty(PropertyName = "started_at")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "ended_at")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "big_blind")]
        public Decimal BigBlind { get; set; }

        [JsonProperty(PropertyName = "small_blind")]
        public Decimal SmallBlind { get; set; }

        [JsonProperty(PropertyName = "buy_in")]
        public Decimal MinCapital { get; set; }

        [JsonProperty(PropertyName = "entry_fee")]
        public Decimal EntryFee { get; set; }

        [JsonProperty(PropertyName = "state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "finished")]
        public string RecStage2 { get; set; }

        [JsonProperty(PropertyName = "min_player")]
        public int MinPlayer { get; set; }

        [JsonProperty(PropertyName = "max_player")]
        public int MaxPlayer { get; set; }

        [JsonProperty(PropertyName = "join_mode")]
        public string PrivacyJoin { get; set; }

        [JsonProperty(PropertyName = "data_sec_mode")]
        public string PrivacyView { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "created_cname")]
        public string CrtByCName { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "upd_by")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "upd_by_cname")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "upd_dt")]
        public DateTime? UpdDT { get; set; }


        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "join_state")]
        public string AgentRecStage { get; set; }

        [JsonProperty(PropertyName = "table_type")]
        public string TableType { get; set; }

        [JsonProperty(PropertyName = "game_type")]
        public string GameType { get; set; }
    }

    public class PokerTranAgentItem {
        [JsonProperty(PropertyName = "poker_tran_agent_roll_rid")]
        public long? PokerTranAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string AgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string PokerNickName { get; set; }

        [JsonProperty(PropertyName = "capital_amt")]
        public decimal? CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "pending_amt")]
        public decimal? PendingAmt { get; set; }

        [JsonProperty(PropertyName = "chip_amt")]
        public decimal? ChipAmt { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt")]
        public decimal? TableChipAmt { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public decimal? WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "in_time")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "out_time")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "join_state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "updated_cname")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "comp_comm_rate")]
        public decimal? CompCommRate { get; set; }

        [JsonProperty(PropertyName = "agent_comm_rate")]
        public decimal? AgentCommRate { get; set; }

        [JsonProperty(PropertyName = "ishost")]
        public char? IsOwner { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "created_cname")]
        public string CrtByCName { get; set; }

        [JsonProperty(PropertyName = "poker_tran_agent_roll_status")]
        public char? PokerTranAgentRollStatus { get; set; }

        [JsonProperty(PropertyName = "is_reserve_player")]
        public string isReservePlayer { get; set; }

        [JsonProperty(PropertyName = "poker_reserve_rid")]
        public long PokerReserveRID { get; set; }

        [JsonProperty(PropertyName = "cust_photo")]
        public string CustPhoto { get; set; }

        [JsonProperty(PropertyName = "cust_nick_name")]
        public string CustNickName { get; set; }

        [JsonProperty(PropertyName = "poker_centre_rid")]
        public long PokerCentreRID { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string tel { get; set; }
    }


    public class PokerInsuranceTranItem {

        [JsonProperty(PropertyName = "poker_insurance_rowid")]
        public long? RowID { get; set; }

        [JsonProperty(PropertyName = "seq_no")]
        public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "capital_chip_amt")]
        public decimal CapitalChipAmt { get; set; }

        [JsonProperty(PropertyName = "pending_chip_amt")]
        public decimal PendingChipAmt { get; set; }

        [JsonProperty(PropertyName = "balance_chip_amt")]
        public decimal BalChipAmt { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public decimal WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "started_at")]
        public DateTime? StartDateTime { get; set; }

        [JsonProperty(PropertyName = "ended_at")]
        public DateTime? EndDateTime { get; set; }

        [JsonProperty(PropertyName = "insurance_status")]
        public char? RecStatus { get; set; }

        [JsonProperty(PropertyName = "updated_cname")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "upd_dt")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "insurance_tran_ratio_list")]
        public List<PokerInsuranceRatioItem> InsuranceTranRatioList { get; set; }
    }

    public class PokerInsuranceRatioItem {

        [JsonProperty(PropertyName = "poker_insurance_rowid")]
        public long? PokerInsTranRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string Agent_CName { get; set; }

        [JsonProperty(PropertyName = "agent_nickname")]
        public string Agent_NickName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string PokerNickName { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal Ratio { get; set; }
    }


    #endregion

}
