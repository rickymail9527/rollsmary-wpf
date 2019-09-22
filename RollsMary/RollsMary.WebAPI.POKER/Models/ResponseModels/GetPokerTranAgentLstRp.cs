using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerTranAgentLstRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "poker_tran_agent_list")]
        public List<PokerTranAgentByTableRidItem> wLst { get; set; }
    }

    public class PokerTranAgentByTableRidItem {
        [JsonProperty(PropertyName = "row_num")]
        public long? RowNum { get; set; }

        [JsonProperty(PropertyName = "poker_tran_agent_roll_rid")]
        public long? PokerTranAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "room_cname")]
        public string RoomCName { get; set; }

        [JsonProperty(PropertyName = "room_ename")]
        public string RoomEName { get; set; }

        [JsonProperty(PropertyName = "table_cname")]
        public string TableCName { get; set; }

        [JsonProperty(PropertyName = "table_ename")]
        public string TableEName { get; set; }

        [JsonProperty(PropertyName = "table_rid")]
        public long? TableRID { get; set; }

        [JsonProperty(PropertyName = "seat_id")]
        public int? SeatID { get; set; }

        [JsonProperty(PropertyName = "seat_type")]
        public string SeatType { get; set; }


        [JsonProperty(PropertyName = "poker_tran_rid")]
        public long? PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentcodein")]
        public string IVRAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentcodedisplay")]
        public string AgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string Agent_CName { get; set; }

        [JsonProperty(PropertyName = "agentcname")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "custnamedisplay")]
        public string CustNameDisplay { get; set; }

        [JsonProperty(PropertyName = "agent_nickname")]
        public string Agent_NickName { get; set; }

        [JsonProperty(PropertyName = "nickname")]
        public string AgentNickName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string PokerNickName { get; set; }

        [JsonProperty(PropertyName = "auth_agent_code_in")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "auth_agent_code_display")]
        public string AuthAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "auth_agent_cname")]
        public string AuthAgent_CName { get; set; }

        [JsonProperty(PropertyName = "auth_agent_nick_name")]
        public string AuthAgent_NickName { get; set; }

        [JsonProperty(PropertyName = "capital_amt")]
        public decimal? CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "chip_amt_list")]
        public List<AmtItem> ChipAmtLst { get; set; }

        [JsonProperty(PropertyName = "chip_amt")]
        public decimal? ChipAmt { get; set; }

        [JsonProperty(PropertyName = "pending_amount")]
        public decimal? PendingAmount { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt_list")]
        public List<AmtItem> TableChipAmtLst { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt")]
        public decimal? TableChipAmt { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public decimal? WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "sys_remark")]
        public string SysRemark { get; set; }

        [JsonProperty(PropertyName = "sms_remark")]
        public string SMSRemark { get; set; }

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

        [JsonProperty(PropertyName = "poker_tran_agent_roll_status")]
        public char? PokerTranAgentRollStatus { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "created_cname")]
        public string CrtByCName { get; set; }

        [JsonProperty(PropertyName = "haveivr")]
        public string HaveIVR { get; set; }

        [JsonProperty(PropertyName = "accounttype")]
        public string AccountType { get; set; }

        [JsonProperty(PropertyName = "is_reserve_player")]
        public string isReservePlayer { get; set; }

        [JsonProperty(PropertyName = "poker_reserve_rid")]
        public long PokerReserveRID { get; set; }


        [JsonProperty(PropertyName = "card_code")]
        public string CardCode { get; set; }

        [JsonProperty(PropertyName = "play_type")]
        public string PlayType { get; set; }

        [JsonProperty(PropertyName = "cust_type")]
        public string CustType { get; set; }

        [JsonProperty(PropertyName = "cust_rid")]
        public long CustRid { get; set; }

        [JsonProperty(PropertyName = "cust_cname")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "cust_nick_name")]
        public string CustNickName { get; set; }

    }

    public class AmtItem {

        [JsonProperty(PropertyName = "poker_agent_roll_capital_rid")]
        public long PokerAgentRollCapitalRID { get; set; }

        [JsonProperty(PropertyName = "seq_no")]
        public int? SeqNo { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public string CrtDate { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public Decimal? Amount { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "leave_action")]
        public string LeaveAction { get; set; }

        [JsonProperty(PropertyName = "void_by")]
        public long? VoidBy { get; set; }

        [JsonProperty(PropertyName = "void_at")]
        public DateTime? VoidDT { get; set; }

    }
}
